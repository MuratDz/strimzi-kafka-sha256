package com.example.kafkaapp.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

@Service
public class KafkaConsumerService {

    private static final Logger log = LoggerFactory.getLogger(KafkaConsumerService.class);

    @KafkaListener(topics = "${kafka.topic:my-topic}", groupId = "${kafka.consumer.group:my-group}")
    public void listen(String message) {
        log.info("Received message: {}", message);
    }
}
