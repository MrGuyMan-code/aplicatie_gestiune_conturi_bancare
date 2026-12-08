package com.bank.app.repositories;

import com.bank.app.entities.Account;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface ReportRepository extends JpaRepository<Account, Long> {

    // R1: Soldul total al băncii (toate conturile INTERNAL)
    @Query(value = "SELECT SUM(balance) AS total FROM accounts WHERE account_type = 'INTERNAL'", nativeQuery = true)
    Double getTotalBankBalance();

    // R2: Top 5 clienți după soldul total
    @Query(value = "SELECT c.client_code AS clientCode, SUM(a.balance) AS total " +
                   "FROM clienti c " +
                   "JOIN accounts a ON c.id = a.client_id " +
                   "GROUP BY c.id " +
                   "ORDER BY total DESC " +
                   "LIMIT 5", nativeQuery = true)
    List<Map<String, Object>> getTopClients();

    // R3: Numărul de tranzacții pe tip
    @Query(value = "SELECT transaction_type AS transactionType, COUNT(*) AS nr " +
                   "FROM transactions_cold " +
                   "GROUP BY transaction_type " +
                   "ORDER BY nr DESC", nativeQuery = true)
    List<Map<String, Object>> getTransactionsByType();

    // R4: Tranzacțiile unui cont intern (IBAN-ul este parametru, nu hardcodat)
    @Query(value = "SELECT le.*, tc.description " +
            "FROM ledger_entries le " +
            "JOIN transactions_cold tc ON le.transaction_id = tc.id " +
            "JOIN accounts a ON le.account_id = a.id " +
            "WHERE a.iban = :iban " +
            "ORDER BY le.created_at DESC",
    countQuery = "SELECT COUNT(*) " +
                 "FROM ledger_entries le " +
                 "JOIN accounts a ON le.account_id = a.id " +
                 "WHERE a.iban = :iban",
    nativeQuery = true)
    Page<Map<String, Object>> getTransactionsByInternalIban(@Param("iban") String iban, Pageable pageable);

    // R5: Conturile unde soldul cache diferă de suma din ledger (reconciliere)
    @Query(value = "SELECT a.iban AS iban, a.balance AS cache, COALESCE(SUM(le.amount), 0) AS ledger " +
                   "FROM accounts a " +
                   "LEFT JOIN ledger_entries le ON a.id = le.account_id " +
                   "GROUP BY a.id " +
                   "HAVING a.balance <> COALESCE(SUM(le.amount), 0)", nativeQuery = true)
    List<Map<String, Object>> getReconciliationDifferences();
    
 // R14: Numărul de clienți noi pe lună (ultimele 6 luni)
    @Query(value = "SELECT DATE_FORMAT(created_at, '%Y-%m') AS luna, COUNT(*) AS clienti_noi " +
                   "FROM clienti " +
                   "WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) " +
                   "GROUP BY luna " +
                   "ORDER BY luna DESC", nativeQuery = true)
    List<Map<String, Object>> getNewClientsPerMonth();

    // R15: Media soldului pe tip de cont (fără conturi interne)
    @Query(value = "SELECT account_type AS accountType, AVG(balance) AS medie_sold " +
                   "FROM accounts " +
                   "WHERE account_type <> 'INTERNAL' " +
                   "GROUP BY account_type " +
                   "ORDER BY medie_sold DESC", nativeQuery = true)
    List<Map<String, Object>> getAverageBalanceByType();

    // R16: Clienții care au cel puțin un cont în EUR
    @Query(value = "SELECT DISTINCT c.client_code " +
                   "FROM clienti c " +
                   "JOIN accounts a ON c.id = a.client_id " +
                   "WHERE a.currency = 'EUR'", nativeQuery = true)
    List<String> getClientsWithEurAccount();

    // R17: Tranzacțiile cu sumă mai mare decât media tuturor tranzacțiilor
    @Query(value = "SELECT transaction_ref, amount, currency, description " +
            "FROM transactions_cold " +
            "WHERE amount > (SELECT AVG(amount) FROM transactions_cold) " +
            "ORDER BY amount DESC",
    countQuery = "SELECT COUNT(*) FROM transactions_cold " +
                 "WHERE amount > (SELECT AVG(amount) FROM transactions_cold)",
    nativeQuery = true)
    Page<Map<String, Object>> getTransactionsAboveAverage(Pageable pageable);

    // R18: Ultima tranzacție pentru fiecare cont (subquery corelat)
    @Query(value = "SELECT a.iban AS iban, le.amount AS amount, le.created_at AS createdAt " +
            "FROM accounts a " +
            "JOIN ledger_entries le ON a.id = le.account_id " +
            "WHERE le.created_at = ( " +
            "    SELECT MAX(le2.created_at) " +
            "    FROM ledger_entries le2 " +
            "    WHERE le2.account_id = a.id " +
            ") " +
            "ORDER BY a.iban",
    countQuery = "SELECT COUNT(*) FROM accounts",
    nativeQuery = true)
    Page<Map<String, Object>> getLastTransactionPerAccount(Pageable pageable);
    
    @Query(value = "SELECT DISTINCT c.client_code " +
            "FROM clienti c " +
            "JOIN accounts a ON c.id = a.client_id " +
            "WHERE a.currency = 'RON'",
    countQuery = "SELECT COUNT(DISTINCT c.id) " +
                 "FROM clienti c " +
                 "JOIN accounts a ON c.id = a.client_id " +
                 "WHERE a.currency = 'RON'",
    nativeQuery = true)
    Page<String> getClientsWithRonAccount(Pageable pageable);

    // R20: Transferuri în ultimele 3 luni (pe lună)
    @Query(value = "SELECT DATE_FORMAT(entry_datetime, '%Y-%m') AS luna, COUNT(*) AS nr_transferuri " +
                   "FROM transactions_cold " +
                   "WHERE transaction_type = 'TRF' " +
                   "AND entry_datetime >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH) " +
                   "GROUP BY luna " +
                   "ORDER BY luna DESC", nativeQuery = true)
    List<Map<String, Object>> getTransfersLast3Months();

    // R21: Volumul total al transferurilor pe lună
    @Query(value = "SELECT DATE_FORMAT(entry_datetime, '%Y-%m') AS luna, SUM(amount) AS volum_total " +
                   "FROM transactions_cold " +
                   "WHERE transaction_type = 'TRF' " +
                   "AND entry_datetime >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH) " +
                   "GROUP BY luna " +
                   "ORDER BY luna DESC", nativeQuery = true)
    List<Map<String, Object>> getTransferVolumeLast3Months();

    // R22: Top 5 conturi după numărul de tranzacții
    @Query(value = "SELECT a.iban, COUNT(le.id) AS nr_tranzactii " +
                   "FROM accounts a " +
                   "JOIN ledger_entries le ON a.id = le.account_id " +
                   "WHERE a.account_type <> 'INTERNAL' " +
                   "GROUP BY a.id " +
                   "ORDER BY nr_tranzactii DESC " +
                   "LIMIT 5", nativeQuery = true)
    List<Map<String, Object>> getTopActiveAccounts();
    
}