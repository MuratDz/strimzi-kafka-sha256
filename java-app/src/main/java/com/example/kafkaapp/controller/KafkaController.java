package com.example.kafkaapp.controller;

import com.example.kafkaapp.service.KafkaProducerService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/kafka")
public class KafkaController {

    private final KafkaProducerService producer;

    public KafkaController(KafkaProducerService producer) {
        this.producer = producer;
    }

    @PostMapping("/send")
    public String send(@RequestParam(defaultValue = "my-topic") String topic,
                       @RequestParam String message) {
        producer.send(topic, message);
        return "Message sent to topic " + topic;
    }
}
