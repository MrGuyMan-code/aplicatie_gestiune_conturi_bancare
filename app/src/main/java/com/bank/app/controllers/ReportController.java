package com.bank.app.controllers;

import com.bank.app.services.ReportService;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/reports")
public class ReportController {

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    @GetMapping("/total-balance")
    public ResponseEntity<Double> getTotalBalance() {
        return ResponseEntity.ok(reportService.getTotalBankBalance());
    }

    @GetMapping("/top-clients")
    public ResponseEntity<List<Map<String, Object>>> getTopClients() {
        return ResponseEntity.ok(reportService.getTopClients());
    }

    @GetMapping("/transactions-by-type")
    public ResponseEntity<List<Map<String, Object>>> getTransactionsByType() {
        return ResponseEntity.ok(reportService.getTransactionsByType());
    }

    @GetMapping("/reconciliation")
    public ResponseEntity<List<Map<String, Object>>> getReconciliation() {
        return ResponseEntity.ok(reportService.getReconciliationDifferences());
    }
    
    @GetMapping("/new-clients")
    public ResponseEntity<List<Map<String, Object>>> getNewClients() {
        return ResponseEntity.ok(reportService.getNewClientsPerMonth());
    }

    @GetMapping("/avg-balance-by-type")
    public ResponseEntity<List<Map<String, Object>>> getAvgBalanceByType() {
        return ResponseEntity.ok(reportService.getAverageBalanceByType());
    }

    @GetMapping("/clients-with-eur")
    public ResponseEntity<List<String>> getClientsWithEur() {
        return ResponseEntity.ok(reportService.getClientsWithEurAccount());
    }

    @GetMapping("/clients-with-ron")
    public ResponseEntity<Page<String>> getClientsWithRon(
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "20") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return ResponseEntity.ok(reportService.getClientsWithRonAccount(pageable));
    }

    @GetMapping("/transactions-above-average")
    public ResponseEntity<Page<Map<String, Object>>> getTransactionsAboveAverage(
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "20") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return ResponseEntity.ok(reportService.getTransactionsAboveAverage(pageable));
    }

    @GetMapping("/last-transaction-per-account")
    public ResponseEntity<Page<Map<String, Object>>> getLastTransactionPerAccount(
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "20") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return ResponseEntity.ok(reportService.getLastTransactionPerAccount(pageable));
    }

    @GetMapping("/internal-transactions")
    public ResponseEntity<Page<Map<String, Object>>> getInternalTransactions(
            @RequestParam("iban") String iban,
            @RequestParam(value = "page", defaultValue = "0") int page,
            @RequestParam(value = "size", defaultValue = "20") int size) {
        Pageable pageable = PageRequest.of(page, size);
        return ResponseEntity.ok(reportService.getTransactionsByInternalIban(iban, pageable));
    }

    @GetMapping("/transfers-last-3-months")
    public ResponseEntity<List<Map<String, Object>>> getTransfersLast3Months() {
        return ResponseEntity.ok(reportService.getTransfersLast3Months());
    }

    @GetMapping("/transfer-volume-last-3-months")
    public ResponseEntity<List<Map<String, Object>>> getTransferVolumeLast3Months() {
        return ResponseEntity.ok(reportService.getTransferVolumeLast3Months());
    }

    @GetMapping("/top-active-accounts")
    public ResponseEntity<List<Map<String, Object>>> getTopActiveAccounts() {
        return ResponseEntity.ok(reportService.getTopActiveAccounts());
    }
}