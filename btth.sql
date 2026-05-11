use rikkeiclinicdb;
-- A 
-- phân tích: tham số đầu vào: p_patient_id, p_product_id, p_stock 
	-- nên dùng IN bởi vì đây là lấy dữ liệu đầu vào từ hệ thống 
    -- còn tb ra thfi dùng out để tar kqua
-- thiết kế luồng 
	-- b1 kiểm tra trạng thái ví
    -- b2 kiểm tra tồn kho sản phẩm
    -- b3 kiểm tra số dư ví
    -- b4 sai: dùng rollback trả kq
    -- b5: đúng: trừ tồn kho, tính tiền, trừ ví, dùng commit để trả kq
-- B 
-- 1
delimiter // 
create procedure ProcessEquipmentPurchase  (
	in p_patient_id int,
    in p_product_id int,
    in p_stock int,
    out p_message varchar(100)
)
begin
    declare v_stock int;
    declare v_price decimal(12,2);
    declare v_balance decimal(12,2);
    declare v_status varchar(20);

    declare exit handler for sqlexception
    begin
        rollback;
        set p_message = 'thất bại: lỗi hệ thống';
    end;
    start transaction;

    select stock, price into v_stock, v_price
    from products
    where product_id = p_product_id;

    select balance, status into v_balance, v_status
    from wallets
    where patient_id = p_patient_id;

    if v_status = 'Inactive' then
        rollback;
        set p_message = 'thất bại: ví đang bị khóa';

    elseif v_stock < p_stock then
        rollback;
        set p_message = 'thất bại: kho không đủ sản phẩm';

    elseif (p_stock * v_price) > v_balance then
        rollback;
        set p_message = 'thất bại: số dư ví không đủ';

    else
        update products
        set stock = stock - p_stock
        where product_id = p_product_id;

        update wallets
        set balance = balance - (p_stock * v_price)
        where patient_id = p_patient_id;

        commit;
        set p_message = 'thành công: đã xử lý đơn hàng';
    end if;
end//
delimiter ;