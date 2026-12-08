package com.bank.app.services;

import com.bank.app.repositories.ReportRepository;


import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class ReportService {

    private final ReportRepository reportRepository;

    public ReportService(ReportRepository reportRepository) {
        this.reportRepository = reportRepository;
    }

    public Double getTotalBankBalance() {
        return reportRepository.getTotalBankBalance();
    }

    public List<Map<String, Object>> getTopClients() {
        return reportRepository.getTopClients();
    }

    public List<Map<String, Object>> getTransactionsByType() {
        return reportRepository.getTransactionsByType();
    }

    public List<Map<String, Object>> getReconciliationDifferences() {
        return reportRepository.getReconciliationDifferences();
    }
    
    public List<Map<String, Object>> getNewClientsPerMonth() {
        return reportRepository.getNewClientsPerMonth();
    }

    public List<Map<String, Object>> getAverageBalanceByType() {
        return reportRepository.getAverageBalanceByType();
    }

    public List<String> getClientsWithEurAccount() {
        return reportRepository.getClientsWithEurAccount();
    }

    public Page<String> getClientsWithRonAccount(Pageable pageable) {
        return reportRepository.getClientsWithRonAccount(pageable);
    }

    public Page<Map<String, Object>> getTransactionsAboveAverage(Pageable pageable) {
        return reportRepository.getTransactionsAboveAverage(pageable);
    }

    public Page<Map<String, Object>> getLastTransactionPerAccount(Pageable pageable) {
        return reportRepository.getLastTransactionPerAccount(pageable);
    }

    public Page<Map<String, Object>> getTransactionsByInternalIban(String iban, Pageable pageable) {
        return reportRepository.getTransactionsByInternalIban(iban, pageable);
    }

    public List<Map<String, Object>> getTransfersLast3Months() {
        return reportRepository.getTransfersLast3Months();
    }

    public List<Map<String, Object>> getTransferVolumeLast3Months() {
        return reportRepository.getTransferVolumeLast3Months();
    }

    public List<Map<String, Object>> getTopActiveAccounts() {
        return reportRepository.getTopActiveAccounts();
    }
}