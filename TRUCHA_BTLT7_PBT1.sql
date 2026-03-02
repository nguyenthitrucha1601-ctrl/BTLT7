-- Bảng KHOA
CREATE TABLE KHOA (
  Makhoa     VARCHAR2(10) PRIMARY KEY,
  Tenkhoa    VARCHAR2(100) UNIQUE,
  Dienthoai  VARCHAR2(20)
);

-- Bảng LOP
CREATE TABLE LOP (
  Malop       VARCHAR2(10) PRIMARY KEY,
  Tenlop      VARCHAR2(100) UNIQUE,
  Khoa        VARCHAR2(50),
  Hedt        VARCHAR2(50),
  Namnhaphoc  NUMBER(4),
  Makhoa      VARCHAR2(10),
  CONSTRAINT fk_lop_khoa FOREIGN KEY (Makhoa) REFERENCES KHOA(Makhoa)
);
SET SERVEROUTPUT ON;
--baitap1
CREATE OR REPLACE PROCEDURE sp_insert_khoa_b1 (
    p_makhoa    IN  KHOA.Makhoa%TYPE,
    p_tenkhoa   IN  KHOA.Tenkhoa%TYPE,
    p_dienthoai IN  KHOA.Dienthoai%TYPE
)
AS
    v_dem NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_dem
    FROM KHOA
    WHERE UPPER(Tenkhoa) = UPPER(p_tenkhoa);

    IF v_dem > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ten khoa da ton tai!');
    ELSE
        INSERT INTO KHOA(Makhoa, Tenkhoa, Dienthoai)
        VALUES (p_makhoa, p_tenkhoa, p_dienthoai);

        DBMS_OUTPUT.PUT_LINE('Nhap KHOA thanh cong!');
        COMMIT;
    END IF;
END;
/
--Test 2 trường hợp
BEGIN
  sp_insert_khoa_b1('K01','Cong nghe thong tin','0909000001');
END;
/

BEGIN
  sp_insert_khoa_b1('K02','Cong nghe thong tin','0909000002'); -- trùng tên khoa
END;
/
--baitap2
CREATE OR REPLACE PROCEDURE sp_insert_lop_b2 (
    p_malop      IN LOP.Malop%TYPE,
    p_tenlop     IN LOP.Tenlop%TYPE,
    p_khoa       IN LOP.Khoa%TYPE,
    p_hedt       IN LOP.Hedt%TYPE,
    p_namnhaphoc IN LOP.Namnhaphoc%TYPE,
    p_makhoa     IN LOP.Makhoa%TYPE
)
AS
    v_dem_tenlop NUMBER := 0;
    v_dem_makhoa NUMBER := 0;
BEGIN
    -- 1) kiểm tra tên lớp
    SELECT COUNT(*)
    INTO v_dem_tenlop
    FROM LOP
    WHERE UPPER(Tenlop) = UPPER(p_tenlop);

    IF v_dem_tenlop > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ten lop da ton tai!');
        RETURN;
    END IF;

    -- 2) kiểm tra mã khoa tồn tại
    SELECT COUNT(*)
    INTO v_dem_makhoa
    FROM KHOA
    WHERE Makhoa = p_makhoa;

    IF v_dem_makhoa = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ma khoa khong ton tai!');
        RETURN;
    END IF;

    -- 3) đủ điều kiện thì insert
    INSERT INTO LOP(Malop, Tenlop, Khoa, Hedt, Namnhaphoc, Makhoa)
    VALUES (p_malop, p_tenlop, p_khoa, p_hedt, p_namnhaphoc, p_makhoa);

    DBMS_OUTPUT.PUT_LINE('Nhap LOP thanh cong!');
    COMMIT;
END;
/
-- đúng (Makhoa K01 có tồn tại)
BEGIN
  sp_insert_lop_b2('L01','DHKTPM17A','CNTT','Chinh quy',2023,'K01');
END;
/

-- trùng tên lớp
BEGIN
  sp_insert_lop_b2('L02','DHKTPM17A','CNTT','Chinh quy',2023,'K01');
END;
/

-- Makhoa không tồn tại
BEGIN
  sp_insert_lop_b2('L03','DHKTPM17B','CNTT','Chinh quy',2023,'K99');
END;
/
--baitap3
CREATE OR REPLACE PROCEDURE sp_insert_khoa_b3 (
    p_makhoa    IN  KHOA.Makhoa%TYPE,
    p_tenkhoa   IN  KHOA.Tenkhoa%TYPE,
    p_dienthoai IN  KHOA.Dienthoai%TYPE,
    p_kq        OUT NUMBER
)
AS
    v_dem NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_dem
    FROM KHOA
    WHERE UPPER(Tenkhoa) = UPPER(p_tenkhoa);

    IF v_dem > 0 THEN
        p_kq := 0;  -- đã tồn tại
    ELSE
        INSERT INTO KHOA(Makhoa, Tenkhoa, Dienthoai)
        VALUES (p_makhoa, p_tenkhoa, p_dienthoai);
        COMMIT;

        p_kq := 1;  -- insert thành công
    END IF;
END;
/
--Test 2 trường hợp
DECLARE
  v_kq NUMBER;
BEGIN
  sp_insert_khoa_b3('K03','He thong thong tin','0909000003', v_kq);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v_kq);
END;
/

DECLARE
  v_kq NUMBER;
BEGIN
  sp_insert_khoa_b3('K04','He thong thong tin','0909000004', v_kq); -- trùng tên
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v_kq);
END;
/
--baitap4
CREATE OR REPLACE PROCEDURE sp_insert_lop_b4 (
    p_malop      IN LOP.Malop%TYPE,
    p_tenlop     IN LOP.Tenlop%TYPE,
    p_khoa       IN LOP.Khoa%TYPE,
    p_hedt       IN LOP.Hedt%TYPE,
    p_namnhaphoc IN LOP.Namnhaphoc%TYPE,
    p_makhoa     IN LOP.Makhoa%TYPE,
    p_kq         OUT NUMBER
)
AS
    v_dem_tenlop NUMBER := 0;
    v_dem_makhoa NUMBER := 0;
BEGIN
    -- kiểm tra tên lớp
    SELECT COUNT(*)
    INTO v_dem_tenlop
    FROM LOP
    WHERE UPPER(Tenlop) = UPPER(p_tenlop);

    IF v_dem_tenlop > 0 THEN
        p_kq := 0;
        RETURN;
    END IF;

    -- kiểm tra mã khoa
    SELECT COUNT(*)
    INTO v_dem_makhoa
    FROM KHOA
    WHERE Makhoa = p_makhoa;

    IF v_dem_makhoa = 0 THEN
        p_kq := 1;
        RETURN;
    END IF;

    -- insert
    INSERT INTO LOP(Malop, Tenlop, Khoa, Hedt, Namnhaphoc, Makhoa)
    VALUES (p_malop, p_tenlop, p_khoa, p_hedt, p_namnhaphoc, p_makhoa);

    COMMIT;
    p_kq := 2;
END;
/
-- TH1: thành công -> 2
DECLARE v_kq NUMBER;
BEGIN
  sp_insert_lop_b4('L10','DHKTPM17C','CNTT','Chinh quy',2023,'K01', v_kq);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v_kq);
END;
/

-- TH2: trùng tên lớp -> 0
DECLARE v_kq NUMBER;
BEGIN
  sp_insert_lop_b4('L11','DHKTPM17C','CNTT','Chinh quy',2023,'K01', v_kq);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v_kq);
END;
/

-- TH3: Makhoa không tồn tại -> 1
DECLARE v_kq NUMBER;
BEGIN
  sp_insert_lop_b4('L12','DHKTPM17D','CNTT','Chinh quy',2023,'K99', v_kq);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v_kq);
END;
/
