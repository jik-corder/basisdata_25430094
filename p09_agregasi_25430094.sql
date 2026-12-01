-- ============================================================================
-- MILESTONE PROYEK 9: Kueri Agregasi Data
-- File     : p09_agregasi_25430094.sql
-- Database : store_094
-- ============================================================================

USE store_094;
SET SESSION sql_mode = (SELECT CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY'));

-- ----------------------------------------------------------------------------
-- KI-1: Mengetahui jumlah transaksi dan total omzet yang dilayani tiap petugas
-- ----------------------------------------------------------------------------
SELECT
    pt.id_petugas,
    pt.nama_petugas,
    COUNT(DISTINCT pj.no_faktur) AS jumlah_transaksi,
    COALESCE(SUM(dp.subtotal), 0) AS total_omzet
FROM petugas pt
LEFT JOIN penjualan pj ON pt.id_petugas = pj.id_petugas
LEFT JOIN detail_penjualan dp ON pj.no_faktur = dp.no_faktur
GROUP BY pt.id_petugas, pt.nama_petugas;

-- ----------------------------------------------------------------------------
-- KI-2: Mengetahui total kuantitas terjual dan pendapatan per jenis barang
-- ----------------------------------------------------------------------------
SELECT
    b.kode_barang,
    b.nama_barang,
    COALESCE(SUM(dp.jumlah), 0) AS total_unit_terjual,
    COALESCE(SUM(dp.subtotal), 0) AS total_pendapatan
FROM barang b
LEFT JOIN detail_penjualan dp ON b.kode_barang = dp.kode_barang
GROUP BY b.kode_barang, b.nama_barang;

-- ----------------------------------------------------------------------------
-- KI-3 (Menggunakan HAVING): Menampilkan barang dengan total pendapatan >= Rp200.000
-- ----------------------------------------------------------------------------
SELECT
    b.kode_barang,
    b.nama_barang,
    SUM(dp.jumlah) AS total_unit_terjual,
    SUM(dp.subtotal) AS total_pendapatan
FROM barang b
JOIN detail_penjualan dp ON b.kode_barang = dp.kode_barang
GROUP BY b.kode_barang, b.nama_barang
HAVING SUM(dp.subtotal) >= 200000;

-- ----------------------------------------------------------------------------
-- KI-4: Mengetahui rekap jumlah faktur dan total penjualan per tanggal transaksi
-- ----------------------------------------------------------------------------
SELECT
    pj.tanggal,
    COUNT(DISTINCT pj.no_faktur) AS jumlah_faktur,
    COALESCE(SUM(dp.subtotal), 0) AS total_penjualan_harian
FROM penjualan pj
LEFT JOIN detail_penjualan dp ON pj.no_faktur = dp.no_faktur
GROUP BY pj.tanggal;

-- ----------------------------------------------------------------------------
-- KI-5 (Menggunakan WITH ROLLUP): Rekap omzet per bulan dan barang beserta subtotal & grand total
-- ----------------------------------------------------------------------------
SELECT
    DATE_FORMAT(pj.tanggal, '%Y-%m') AS periode_bulan,
    b.nama_barang,
    SUM(dp.subtotal) AS total_omzet
FROM penjualan pj
JOIN detail_penjualan dp ON pj.no_faktur = dp.no_faktur
JOIN barang b ON dp.kode_barang = b.kode_barang
GROUP BY DATE_FORMAT(pj.tanggal, '%Y-%m'), b.nama_barang WITH ROLLUP;
