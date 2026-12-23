package com.example.demo.controller;

import com.example.demo.dto.ForecastRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.client.RestTemplate;

@RestController
@RequestMapping("/api/v1/forecast")
@CrossOrigin(originPatterns = "*")
public class ForecastController {

    @Autowired
    private RestTemplate restTemplate;

    @Value("${AI_ENGINE_URL:http://127.0.0.1:8000}")
    private String aiEngineUrl;

    @GetMapping("/crops")
    public ResponseEntity<Object> getCrops() {
        Object response = restTemplate.getForObject(aiEngineUrl + "/api/v1/forecast/crops", Object.class);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/bootstrap")
    public ResponseEntity<Object> getForecastBootstrap() {
        Object response = restTemplate.getForObject(aiEngineUrl + "/api/v1/forecast/bootstrap", Object.class);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/crops/prices")
    public ResponseEntity<Object> getCropsPrices(@RequestParam(value = "limit", defaultValue = "30") int limit) {
        Object response = restTemplate.getForObject(aiEngineUrl + "/api/v1/forecast/crops/prices?limit=" + limit, Object.class);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/regions")
    public ResponseEntity<Object> getRegions(@RequestParam("crop") String crop) {
        Object response = restTemplate.getForObject(aiEngineUrl + "/api/v1/forecast/regions?crop=" + crop, Object.class);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/predict")
    public ResponseEntity<Object> predictForecast(@RequestBody ForecastRequest request) {
        Object response = restTemplate.postForObject(aiEngineUrl + "/api/v1/forecast/predict", request, Object.class);
        return ResponseEntity.ok(response);
    }
}
