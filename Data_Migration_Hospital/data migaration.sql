create database hospital;
use hospital;

-- Creating Department Table
create table department(
department_id int auto_increment primary key,
department_name varchar(50) );

-- create doctors table 
create table doctor(
doctor_id int auto_increment primary key,
doctor_name varchar(100),
doctor_specialization varchar(50),
doctor_role varchar(10),
doctor_department_id int,
foreign key(doctor_department_id) references department(department_id)
);


-- creating patient table
create table patient(
patient_id  int auto_increment primary key,
patient_name varchar(50),
patient_dob date ,
patient_gender varchar(10),
patient_phone varchar(13),
check(patient_gender in('M','F','O')));

-- appointment table

create table appointment(
appointment_id int auto_increment primary key,
appointment_patient_id int,
appointment_doctor_id int,
appointment_time datetime,
appointment_status varchar(10),
check(appointment_status in('Cancelled',
'Completed',
'Scheduled')),
foreign key(appointment_patient_id) references patient(patient_id),
foreign key(appointment_doctor_id) references doctor(doctor_id));



-- presciption table
create table prescription(
prescription_id int auto_increment primary key,
prescription_appointment_id int,
prescription_medication varchar(100),
prescription_dosage	varchar(100),
foreign key(prescription_appointment_id) references appointment(appointment_id));

-- create table bill
create table bill(
bill_id int auto_increment primary key,
bill_appointment_id int,
bill_amount decimal(10,2),
bill_paid tinyint(1),
bill_date datetime default current_timestamp,
foreign key(bill_appointment_id) references appointment(appointment_id)
);

-- creating lab table

create table lab_report(
report_id int auto_increment primary key,
report_appointment_id int,
report_data	varchar(200),
report_date datetime default current_timestamp,
foreign key(report_appointment_id) references appointment(appointment_id)
);


-- ----------------------------Get Columns from Hospital Data Table inserting into tables----------------------------
SELECT group_concat(concat('`',COLUMN_NAME ,'`'))
FROM INFORMATION_SCHEMA.COLUMNS
WHERE 
TABLE_SCHEMA='hospital'
AND TABLE_NAME='hospital'
and COLUMN_NAME LIKE 'Departments.%';


insert into department(department_id,department_name)
select `Departments.DepartmentID`,`Departments.Name` from hospital where `Departments.DepartmentID` <> '' ;

-- insert into doctor table
SELECT group_concat(concat('`',COLUMN_NAME ,'`'))
FROM INFORMATION_SCHEMA.COLUMNS
WHERE 
TABLE_SCHEMA='hospital'
AND TABLE_NAME='hospital'
and COLUMN_NAME LIKE 'Doctors.%';

select group_concat(column_name) from 
information_schema.columns
where table_schema = 'hospital' and table_name = 'doctor';

insert into doctor(doctor_department_id,doctor_id,doctor_name,doctor_role,doctor_specialization)
select `Doctors.DepartmentID`,`Doctors.DoctorID`,`Doctors.Name`,`Doctors.Role`,`Doctors.Specialization`
from hospital where `Doctors.DepartmentID` <> '';

-- inserting into patient table
select group_concat(concat('`',column_name,'`')) from information_schema.columns
where table_schema = 'hospital' and table_name = 'hospital' and column_name like 'Patients.%';

select group_concat(column_name) from information_schema.columns where table_schema = 'hospital' and
table_name = 'patient'; 


insert into patient(patient_dob,patient_gender,patient_id,patient_name,patient_phone)
select str_to_date(NULLIF(`Patients.DateOfBirth`, ''),'%d-%m-%Y'),`Patients.Gender`,`Patients.PatientID`,`Patients.Name`,`Patients.Phone`
from hospital where `Patients.PatientID` <> '';

-- inserting into appointment table
select group_concat(concat('`',column_name,'`')) from information_schema.columns
where table_schema = 'hospital' and table_name = 'hospital' and column_name like 'Appointments.%';

select group_concat(column_name) from information_schema.columns where table_schema = 'hospital' and
table_name = 'appointment';

insert into appointment(appointment_doctor_id,appointment_id,appointment_patient_id,appointment_status,appointment_time)
select `Appointments.DoctorID`,`Appointments.AppointmentID`,`Appointments.PatientID`,`Appointments.Status`,
str_to_date(`Appointments.AppointmentTime`,'%d-%m-%Y %H:%i')
from hospital where `Appointments.AppointmentID` <> '';

-- inserting into prescription table
select group_concat(concat('`',column_name,'`')) from information_schema.columns
where table_schema = 'hospital' and table_name = 'hospital' and column_name like 'Prescriptions.%';

select group_concat(column_name) from information_schema.columns where table_schema = 'hospital' and
table_name = 'prescription';

insert into prescription(prescription_appointment_id,prescription_dosage,prescription_id,prescription_medication)
select `Prescriptions.AppointmentID`,`Prescriptions.Dosage`,`Prescriptions.PrescriptionID`,`Prescriptions.Medication`
from hospital where `Prescriptions.PrescriptionID` <> '';


-- inserting into bills
select group_concat(concat('`',column_name,'`')) from information_schema.columns
where table_schema = 'hospital' and table_name = 'hospital' and column_name like 'Bills.%';

select group_concat(column_name) from information_schema.columns where table_schema = 'hospital' and
table_name = 'bill';

insert into bill(bill_amount,bill_appointment_id,bill_date,bill_id,bill_paid)
select `Bills.Amount`,`Bills.AppointmentID`,str_to_date(`Bills.BillDate`,'%Y-%m-%d %H:%i:%s'),`Bills.BillID`,`Bills.Paid` from hospital
where `Bills.BillID` <> '';

-- inserting into lab_report
select group_concat(concat('`',column_name,'`')) from information_schema.columns
where table_schema = 'hospital' and table_name = 'hospital' and column_name like 'LabReports.%';

select group_concat(column_name) from information_schema.columns where table_schema = 'hospital' and
table_name = 'lab_report';

insert into lab_report(report_appointment_id,report_data,report_date,report_id)
select `LabReports.AppointmentID`,`LabReports.ReportData`,str_to_date(`LabReports.CreatedAt`, '%Y-%m-%d %H:%i:%s'),`LabReports.ReportID`
from hospital where `LabReports.ReportID` <> '';




-- point 4

delimiter $$
create trigger appointment_insertion_cheak
before insert on appointment
for each row
begin

if new.appointment_time < now()
then
SIGNAL SQLSTATE '45000'
set message_text = "Error: In past appointment Can't be scheduled.";
end if;

if exists(
select * from appointment where
appointment_doctor_id = new.appointment_doctor_id and
appointment_time = new.appointment_time and appointment_status in('Scheduled'))
then 
SIGNAL SQLSTATE '45000'
set message_text = 'Doctor has already an apponitment in that time.';
end if;

end $$
delimiter ;


INSERT INTO APPOINTMENT (appointment_patient_id,appointment_doctor_id,appointment_time,appointment_status)
VALUES(1,1,'2026-01-06 16:55:00','Scheduled');

INSERT INTO APPOINTMENT (appointment_patient_id,appointment_doctor_id,appointment_time,appointment_status)
VALUES(5,5,'2026-01-06 16:30:00','Scheduled');


-- point 5
delimiter $$
create procedure view_appointment(in use_name varchar(50),in doc_pw varchar(50))
begin
declare doc_id int;
declare dept_id int;
declare doc_role varchar(50);

select doctor_id into doc_id from doctor_credentials where user_name = use_name and password = doc_pw;

select doctor_role,doctor_department_id into doc_role,dept_id from doctor where doctor_id = doc_id;

if doc_role = 'Senior' then
select p.patient_id,p.patient_name,p.patient_gender,p.patient_dob,d.doctor_name,a.appointment_time,a.appointment_id,
l.report_data,pr.prescription_medication,pr.prescription_dosage
from appointment a join doctor d on a.appointment_doctor_id = d.doctor_id
join patient p on a.appointment_patient_id = p.patient_id
left join lab_report l on a.appointment_id = l.report_appointment_id
left join prescription pr on a.appointment_id = pr.prescription_appointment_id
where d.doctor_department_id = dept_id;

else
select p.patient_id,p.patient_name,p.patient_gender,p.patient_dob,d.doctor_name,a.appointment_time,a.appointment_id,
l.report_data,pr.prescription_medication,pr.prescription_dosage
from appointment a join doctor d on a.appointment_doctor_id = d.doctor_id
join patient p on a.appointment_patient_id = p.patient_id
left join lab_report l on a.appointment_id = l.report_appointment_id
left join prescription pr on a.appointment_id = pr.prescription_appointment_id
where d.doctor_id = doc_id;
end if;

end $$

delimiter ;








