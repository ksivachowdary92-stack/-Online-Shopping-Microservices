package com.ecommerce.paymentservice.service;

import com.ecommerce.paymentservice.entity.Payment;
import com.ecommerce.paymentservice.exception.PaymentNotFoundException;
import com.ecommerce.paymentservice.repository.PaymentRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PaymentService {

    private final PaymentRepository repository;

    public PaymentService(PaymentRepository repository) {
        this.repository = repository;
    }

    public Payment processPayment(Payment payment) {
        // Simulated payment processing (never store real card details)
        String method = payment.getPaymentMethod().trim().toUpperCase();
        payment.setPaymentMethod(method);

        if ("COD".equals(method)) {
            payment.setStatus("PENDING");
        } else {
            // Simulate payment gateway approval for positive amounts
            payment.setStatus(payment.getAmount() > 0 ? "SUCCESS" : "FAILED");
        }
        return repository.save(payment);
    }

    public List<Payment> getAllPayments() {
        return repository.findAll();
    }

    public Payment getPaymentById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new PaymentNotFoundException(id));
    }

    public List<Payment> getPaymentsByOrderId(Long orderId) {
        return repository.findByOrderId(orderId);
    }
}

