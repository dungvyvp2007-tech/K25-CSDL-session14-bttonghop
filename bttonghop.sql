delimiter //

create procedure ProcessEquipmentPurchase (
    in p_Mabenhnhan int,
    in p_Masanpham int,
    in p_soluong int,
    out p_thongbao varchar(100)
)
begin 
    declare v_stock int;
    declare v_price decimal(18,2);
    declare v_balance decimal(18,2);
    declare v_status varchar(20);
    declare v_totalPay decimal(18,2);

    declare exit handler for sqlexception
    begin
        rollback;
        set p_thongbao = 'Lỗi hệ thống: Giao dịch thất bại';
    end;

    start transaction;


    select stock, price into v_stock, v_price 
    from products 
    where product_id = p_Masanpham ;

    select balance, status into v_balance, v_status 
    from wallets 
    where patient_id = p_Mabenhnhan ;

    
    if v_stock is null or p_soluong > v_stock then 
        set p_thongbao = 'Thất bại: Kho không đủ sản phẩm';
        rollback;
    
    elseif v_status = 'Inactive' then 
        set p_thongbao = 'Thất bại: Ví đang bị khóa';
        rollback;

    else
        set v_totalPay = v_price * p_soluong;

        if v_totalPay > v_balance then 
            set p_thongbao = 'Thất bại: Số dư ví không đủ';
            rollback;
        else 
            update products 
            set stock = stock - p_soluong 
            where product_id = p_Masanpham;

            update wallets 
            set balance = balance - v_totalPay 
            where patient_id = p_Mabenhnhan;

            commit;
            set p_thongbao = 'Thành công: Đã xử lý đơn hàng';
        end if;
    end if;

end //

delimiter ;


UPDATE Wallets SET status = 'Active' WHERE patient_id = 3;
CALL ProcessEquipmentPurchase(3, 1, 1, @message);
SELECT @message AS Result;

CALL ProcessEquipmentPurchase(1, 1, 50, @message);
SELECT @message AS Result;


CALL ProcessEquipmentPurchase(2, 1, 1, @message);
SELECT @message AS Result;


UPDATE Wallets SET status = 'Inactive' WHERE patient_id = 1;
CALL ProcessEquipmentPurchase(1, 1, 1, @message);
SELECT @message AS Result;
