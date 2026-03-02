SET SERVEROUTPUT ON;
CREATE TABLE tblChucVu (
  MaCV  VARCHAR2(10) PRIMARY KEY,
  TenCV VARCHAR2(100) NOT NULL
);

CREATE TABLE tblNhanVien (
  MaNV        VARCHAR2(10) PRIMARY KEY,
  MaCV        VARCHAR2(10) NOT NULL,
  TenNV       VARCHAR2(100) NOT NULL,
  NgaySinh    DATE,
  LuongCanBan NUMBER(12,2) DEFAULT 0,
  NgayCong    NUMBER(5,2)  DEFAULT 0,
  PhuCap      NUMBER(12,2) DEFAULT 0,
  CONSTRAINT fk_nv_cv FOREIGN KEY (MaCV) REFERENCES tblChucVu(MaCV)
);

---------------------------------------
-- C) Chèn dữ liệu mẫu
---------------------------------------

-- 4 chức vụ
INSERT INTO tblChucVu VALUES ('CV01', 'Giam doc');
INSERT INTO tblChucVu VALUES ('CV02', 'Truong phong');
INSERT INTO tblChucVu VALUES ('CV03', 'Nhan vien');
INSERT INTO tblChucVu VALUES ('CV04', 'Ke toan');

-- 3 nhân viên
INSERT INTO tblNhanVien(MaNV, MaCV, TenNV, NgaySinh, LuongCanBan, NgayCong, PhuCap)
VALUES ('NV01','CV03','Nguyen Van A', TO_DATE('2000-05-10','YYYY-MM-DD'), 5000000, 26, 300000);

INSERT INTO tblNhanVien(MaNV, MaCV, TenNV, NgaySinh, LuongCanBan, NgayCong, PhuCap)
VALUES ('NV02','CV02','Tran Thi B', TO_DATE('1998-12-01','YYYY-MM-DD'), 8000000, 24, 800000);

INSERT INTO tblNhanVien(MaNV, MaCV, TenNV, NgaySinh, LuongCanBan, NgayCong, PhuCap)
VALUES ('NV03','CV04','Le Van C', TO_DATE('1999-03-20','YYYY-MM-DD'), 6500000, 25, 500000);

COMMIT;

---------------------------------------
-- D.a) SP_Them_Nhan_Vien
---------------------------------------
CREATE OR REPLACE PROCEDURE SP_Them_Nhan_Vien (
  p_MaNV        IN tblNhanVien.MaNV%TYPE,
  p_MaCV        IN tblNhanVien.MaCV%TYPE,
  p_TenNV       IN tblNhanVien.TenNV%TYPE,
  p_NgaySinh    IN tblNhanVien.NgaySinh%TYPE,
  p_LuongCanBan IN tblNhanVien.LuongCanBan%TYPE,
  p_NgayCong    IN tblNhanVien.NgayCong%TYPE,
  p_PhuCap      IN tblNhanVien.PhuCap%TYPE
)
AS
  v_dem_cv NUMBER := 0;
BEGIN
  SELECT COUNT(*) INTO v_dem_cv
  FROM tblChucVu
  WHERE MaCV = p_MaCV;

  IF v_dem_cv = 0 THEN
    DBMS_OUTPUT.PUT_LINE('MaCV khong ton tai trong tblChucVu!');
    RETURN;
  END IF;

  INSERT INTO tblNhanVien(MaNV, MaCV, TenNV, NgaySinh, LuongCanBan, NgayCong, PhuCap)
  VALUES (p_MaNV, p_MaCV, p_TenNV, p_NgaySinh, p_LuongCanBan, p_NgayCong, p_PhuCap);

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Them nhan vien thanh cong!');
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    DBMS_OUTPUT.PUT_LINE('MaNV da ton tai (trung khoa chinh)!');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
END;
/
---------------------------------------
-- D.b) SP_CapNhat_Nhan_Vien
---------------------------------------
CREATE OR REPLACE PROCEDURE SP_CapNhat_Nhan_Vien (
  p_MaNV        IN tblNhanVien.MaNV%TYPE,
  p_MaCV        IN tblNhanVien.MaCV%TYPE,
  p_TenNV       IN tblNhanVien.TenNV%TYPE,
  p_NgaySinh    IN tblNhanVien.NgaySinh%TYPE,
  p_LuongCanBan IN tblNhanVien.LuongCanBan%TYPE,
  p_NgayCong    IN tblNhanVien.NgayCong%TYPE,
  p_PhuCap      IN tblNhanVien.PhuCap%TYPE
)
AS
  v_dem_cv NUMBER := 0;
  v_dem_nv NUMBER := 0;
BEGIN
  -- kiểm tra nhân viên tồn tại
  SELECT COUNT(*) INTO v_dem_nv
  FROM tblNhanVien
  WHERE MaNV = p_MaNV;

  IF v_dem_nv = 0 THEN
    DBMS_OUTPUT.PUT_LINE('MaNV khong ton tai!');
    RETURN;
  END IF;

  -- kiểm tra chức vụ tồn tại
  SELECT COUNT(*) INTO v_dem_cv
  FROM tblChucVu
  WHERE MaCV = p_MaCV;

  IF v_dem_cv = 0 THEN
    DBMS_OUTPUT.PUT_LINE('MaCV khong ton tai trong tblChucVu!');
    RETURN;
  END IF;

  UPDATE tblNhanVien
  SET MaCV        = p_MaCV,
      TenNV       = p_TenNV,
      NgaySinh    = p_NgaySinh,
      LuongCanBan = p_LuongCanBan,
      NgayCong    = p_NgayCong,
      PhuCap      = p_PhuCap
  WHERE MaNV = p_MaNV;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Cap nhat nhan vien thanh cong!');
END;
/
---------------------------------------
-- D.c) SP_LuongLN (không tham số)
---------------------------------------
CREATE OR REPLACE PROCEDURE SP_LuongLN
AS
  v_luong NUMBER(18,2);
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== BANG LUONG ===');

  FOR r IN (
    SELECT MaNV, TenNV, LuongCanBan, NgayCong, PhuCap
    FROM tblNhanVien
    ORDER BY MaNV
  ) LOOP
    v_luong := NVL(r.LuongCanBan,0) * NVL(r.NgayCong,0) + NVL(r.PhuCap,0);

    DBMS_OUTPUT.PUT_LINE(
      'MaNV: ' || r.MaNV ||
      ' | TenNV: ' || r.TenNV ||
      ' | Luong = ' || TO_CHAR(v_luong)
    );
  END LOOP;
END;
/
--them nhan vien
BEGIN
  SP_Them_Nhan_Vien('NV04','CV03','Pham Thi D', TO_DATE('2001-01-01','YYYY-MM-DD'),
                    5500000, 26, 200000);
END;
/

BEGIN
  SP_Them_Nhan_Vien('NV05','CV99','Pham Thi E', TO_DATE('2001-01-01','YYYY-MM-DD'),
                    5500000, 26, 200000); -- sai MaCV
END;
/
--capnhat
BEGIN
  SP_CapNhat_Nhan_Vien('NV01','CV02','Nguyen Van A (Update)',
                       TO_DATE('2000-05-10','YYYY-MM-DD'),
                       6000000, 25, 400000);
END;
/

BEGIN
  SP_CapNhat_Nhan_Vien('NV01','CV99','Nguyen Van A',
                       TO_DATE('2000-05-10','YYYY-MM-DD'),
                       6000000, 25, 400000); -- sai MaCV
END;
/
--tính lương
BEGIN
  SP_LuongLN;
END;
/

--PHIEUBAITAP3
CREATE OR REPLACE PROCEDURE sp_them_nhan_vien1 (
  p_MaNV     IN  tblNhanVien.MaNV%TYPE,
  p_MaCV     IN  tblNhanVien.MaCV%TYPE,
  p_TenNV    IN  tblNhanVien.TenNV%TYPE,
  p_NgaySinh IN  tblNhanVien.NgaySinh%TYPE,
  p_LuongCB  IN  tblNhanVien.LuongCanBan%TYPE,
  p_NgayCong IN  tblNhanVien.NgayCong%TYPE,
  p_PhuCap   IN  tblNhanVien.PhuCap%TYPE,
  p_KQ       OUT NUMBER
)
AS
  v_dem_cv NUMBER := 0;
BEGIN
  SELECT COUNT(*) INTO v_dem_cv
  FROM tblChucVu
  WHERE MaCV = p_MaCV;

  IF v_dem_cv = 0 THEN
    p_KQ := 0;  -- MaCV chưa tồn tại
    RETURN;
  END IF;

  INSERT INTO tblNhanVien(MaNV, MaCV, TenNV, NgaySinh, LuongCanBan, NgayCong, PhuCap)
  VALUES (p_MaNV, p_MaCV, p_TenNV, p_NgaySinh, p_LuongCB, p_NgayCong, p_PhuCap);

  COMMIT;
  p_KQ := 1; -- chèn thành công
EXCEPTION
  WHEN OTHERS THEN
    p_KQ := -1; -- lỗi khác (tuỳ bạn có thể bỏ)
END;
/
--kiemtra
DECLARE v NUMBER;
BEGIN
  sp_them_nhan_vien1('NV10','CV03','Test NV10',TO_DATE('2001-01-01','YYYY-MM-DD'),5000000,26,200000,v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v);
END;
/

DECLARE v NUMBER;
BEGIN
  sp_them_nhan_vien1('NV11','CV99','Test NV11',TO_DATE('2001-01-01','YYYY-MM-DD'),5000000,26,200000,v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v); -- sẽ ra 0 vì MaCV không tồn tại
END;
/
--2) Sửa thủ tục: kiểm tra thêm MaNV trùng lặp
CREATE OR REPLACE PROCEDURE sp_them_nhan_vien2 (
  p_MaNV     IN  tblNhanVien.MaNV%TYPE,
  p_MaCV     IN  tblNhanVien.MaCV%TYPE,
  p_TenNV    IN  tblNhanVien.TenNV%TYPE,
  p_NgaySinh IN  tblNhanVien.NgaySinh%TYPE,
  p_LuongCB  IN  tblNhanVien.LuongCanBan%TYPE,
  p_NgayCong IN  tblNhanVien.NgayCong%TYPE,
  p_PhuCap   IN  tblNhanVien.PhuCap%TYPE,
  p_KQ       OUT NUMBER
)
AS
  v_dem_nv NUMBER := 0;
  v_dem_cv NUMBER := 0;
BEGIN
  -- 1) kiểm tra trùng MaNV
  SELECT COUNT(*) INTO v_dem_nv
  FROM tblNhanVien
  WHERE MaNV = p_MaNV;

  IF v_dem_nv > 0 THEN
    p_KQ := 0; -- MaNV đã tồn tại
    RETURN;
  END IF;

  -- 2) kiểm tra MaCV tồn tại
  SELECT COUNT(*) INTO v_dem_cv
  FROM tblChucVu
  WHERE MaCV = p_MaCV;

  IF v_dem_cv = 0 THEN
    p_KQ := 1; -- MaCV chưa tồn tại
    RETURN;
  END IF;

  -- 3) chèn
  INSERT INTO tblNhanVien(MaNV, MaCV, TenNV, NgaySinh, LuongCanBan, NgayCong, PhuCap)
  VALUES (p_MaNV, p_MaCV, p_TenNV, p_NgaySinh, p_LuongCB, p_NgayCong, p_PhuCap);

  COMMIT;
  p_KQ := 2; -- chèn thành công
EXCEPTION
  WHEN OTHERS THEN
    p_KQ := -1;
END;
/
--kiemtra
-- TH1: chèn thành công -> 2 (đổi MaNV chưa có, MaCV có)
DECLARE v NUMBER;
BEGIN
  sp_them_nhan_vien2('NV12','CV03','Test NV12',TO_DATE('2002-02-02','YYYY-MM-DD'),5000000,25,100000,v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v);
END;
/

-- TH2: trùng MaNV -> 0 (NV12 vừa chèn)
DECLARE v NUMBER;
BEGIN
  sp_them_nhan_vien2('NV12','CV03','Test NV12',TO_DATE('2002-02-02','YYYY-MM-DD'),5000000,25,100000,v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v);
END;
/

-- TH3: MaCV không tồn tại -> 1
DECLARE v NUMBER;
BEGIN
  sp_them_nhan_vien2('NV13','CV99','Test NV13',TO_DATE('2002-02-02','YYYY-MM-DD'),5000000,25,100000,v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v);
END;
/
--3) Thủ tục cập nhật NgaySinh theo MaNV (có OUT)
CREATE OR REPLACE PROCEDURE sp_capnhat_ngaysinh_nv (
  p_MaNV     IN  tblNhanVien.MaNV%TYPE,
  p_NgaySinh IN  tblNhanVien.NgaySinh%TYPE,
  p_KQ       OUT NUMBER
)
AS
  v_dem NUMBER := 0;
BEGIN
  SELECT COUNT(*) INTO v_dem
  FROM tblNhanVien
  WHERE MaNV = p_MaNV;

  IF v_dem = 0 THEN
    p_KQ := 0; -- không tìm thấy
    RETURN;
  END IF;

  UPDATE tblNhanVien
  SET NgaySinh = p_NgaySinh
  WHERE MaNV = p_MaNV;

  COMMIT;
  p_KQ := 1; -- cập nhật thành công
END;
/
--kiemtra
-- Có nhân viên -> 1
DECLARE v NUMBER;
BEGIN
  sp_capnhat_ngaysinh_nv('NV01', TO_DATE('2000-01-15','YYYY-MM-DD'), v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v);
END;
/

-- Không có -> 0
DECLARE v NUMBER;
BEGIN
  sp_capnhat_ngaysinh_nv('NV99', TO_DATE('2000-01-15','YYYY-MM-DD'), v);
  DBMS_OUTPUT.PUT_LINE('KQ = ' || v);
END;
/