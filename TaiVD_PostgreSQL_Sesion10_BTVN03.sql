create database session10;

create schema btvn03;

set search_path to btvn03;

create table employees
(
    id       serial primary key,
    name     varchar(100),
    position varchar(100),
    salary   numeric
);


--1. Tạo bảng employees_log với cấu trúc phù hợp
create table employees_log
(
    log_id      serial primary key,
    employee_id int,
    operation   varchar(10),
    old_data    jsonb,
    new_data    jsonb,
    change_time timestamp default now()
);

--2. Viết Function Trigger bằng PL/pgSQL
create or replace function log_employee_change()
    returns trigger
    language plpgsql
as
$$
begin
    if tg_op = 'INSERT' then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (new.id, tg_op, null, row_to_json(new));
        return new;
    end if;

    if tg_op = 'UPDATE' then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (new.id, tg_op, row_to_json(old), row_to_json(new));
        return new;
    end if;

    if tg_op = 'DELETE' then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (old.id, tg_op, row_to_json(old), null);
        return old;
    end if;

    return null;
end;
$$;
--3. Tạo Trigger gắn với bảng employees
create trigger trg_employee_change
    after insert or update or delete
    on employees
    for each row
execute function log_employee_change();
--4. Thực hành: chèn, cập nhật và xóa dữ liệu nhân viên, kiểm tra log có chính xác không
-- a. thử insert (thêm mới)
insert into employees (name, position, salary)
values ('nguyễn văn a', 'developer', 1500);

-- b. thử update (cập nhật lương từ 1500 lên 2000)
update employees
set salary = 2000
where id = 1;

-- c. thử delete (đuổi việc)
delete
from employees
where id = 1;

-- d. cùng xem lại toàn bộ lịch sử thăng trầm của nhân viên này
select *
from employees_log
order by log_id;