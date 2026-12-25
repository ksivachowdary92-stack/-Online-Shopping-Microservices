package com.ecommerce.orderservice.service;

import com.ecommerce.orderservice.client.PaymentClient;
import com.ecommerce.orderservice.client.ProductClient;
import com.ecommerce.orderservice.client.UserClient;
import com.ecommerce.orderservice.dto.OrderRequest;
import com.ecommerce.orderservice.dto.PaymentDto;
import com.ecommerce.orderservice.dto.ProductDto;
import com.ecommerce.orderservice.entity.Order;
import com.ecommerce.orderservice.exception.OrderNotFoundException;
import com.ecommerce.orderservice.repository.OrderRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class OrderService {

    private final OrderRepository repository;
    private final UserClient userClient;
    private final ProductClient productClient;
    private final PaymentClient paymentClient;

    public OrderService(
            OrderRepository repository,
            UserClient userClient,
            ProductClient productClient,
            PaymentClient paymentClient) {
        this.repository = repository;
        this.userClient = userClient;
        this.productClient = productClient;
        this.paymentClient = paymentClient;
    }

    public Order placeOrder(OrderRequest request) {
        // 1. Validate user exists via User Service (OpenFeign)
        userClient.getUserById(request.getUserId());

        // 2. Fetch product details & validate stock via Product Service (OpenFeign)
        ProductDto product = productClient.getProductById(request.getProductId());
        if (product.getQuantity() < request.getQuantity()) {
            throw new IllegalArgumentException(
                    "Insufficient stock for product '" + product.getName()
                            + "'. Available: " + product.getQuantity());
        }

        // 3. Calculate total and save initial order as PENDING
        String paymentMethod = (request.getPaymentMethod() == null || request.getPaymentMethod().isBlank())
                ? "UPI"
                : request.getPaymentMethod().trim().toUpperCase();

        Order order = new Order();
        order.setUserId(request.getUserId());
        order.setProductId(product.getId());
        order.setProductName(product.getName());
        order.setQuantity(request.getQuantity());
        order.setUnitPrice(product.getPrice());
        order.setTotalAmount(product.getPrice() * request.getQuantity());
        order.setPaymentMethod(paymentMethod);
        order.setStatus("PENDING");
        order = repository.save(order);

        // 4. Process simulated payment via Payment Service (OpenFeign)
        PaymentDto paymentResponse = paymentClient.processPayment(
                new PaymentDto(order.getId(), order.getTotalAmount(), paymentMethod));

        order.setPaymentId(paymentResponse.getId());

        // 5. Update order status and reduce stock if payment succeeded or COD
        if ("SUCCESS".equalsIgnoreCase(paymentResponse.getStatus())) {
            productClient.reduceStock(product.getId(), request.getQuantity());
            order.setStatus("CONFIRMED");
        } else if ("PENDING".equalsIgnoreCase(paymentResponse.getStatus())) {
            productClient.reduceStock(product.getId(), request.getQuantity());
            order.setStatus("PENDING_PAYMENT");
        } else {
            order.setStatus("PAYMENT_FAILED");
        }

        return repository.save(order);
    }

    public List<Order> getAllOrders() {
        return repository.findAll();
    }

    public Order getOrderById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new OrderNotFoundException(id));
    }

    public List<Order> getOrdersByUserId(Long userId) {
        return repository.findByUserId(userId);
    }

    public Order updateOrderStatus(Long id, String status) {
        if (status == null || status.isBlank()) {
            throw new IllegalArgumentException("Order status cannot be empty");
        }
        Order order = getOrderById(id);
        order.setStatus(status.trim().toUpperCase());
        return repository.save(order);
    }
}

