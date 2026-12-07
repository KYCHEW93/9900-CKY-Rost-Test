-- Run AFTER schema.sql. Placeholder staff data from your Rx listing + leave codes.

insert into sched_leave_codes(code,description,remark) values
('ANL','Annual Leave','Once the employee’s leave application has been approved by their superior, it will automatically be reflected in the attendance record. Therefore, there is no need to update the leave details separately when uploading the work schedule.'),
('MCL','Medical Leave',null),
('MRL','Marriage Leave',null),
('MTL','Maternity Leave',null),
('CPL','Compassionate Leave',null),
('UPL','Unpaid Leave',null),
('RPL','Replacement Leave',null),
('PTL','Paternity Leave',null),
('HPL','Hospitalization Leave',null),
('SOCSO','Socso Leave',null),
('QTL','Quarantine Leave',null),
('CML','Calamity Leave',null),
('OTL','On Site Visit',null),
('PSCL','Parents Special Care Leave',null),
('SBL','Sabbatical Leave',null),
('EXL','Exam Leave',null),
('WFH','Work From Home',null),
('OST','On Site Training',null),
('PH','Public Holiday','The public holiday (PH) listing has already been uploaded into Rymnet. Therefore, there is no need to update the PH details separately when uploading the work schedule.'),
('OD','Off Day','The schedule need to be updated when it is uploaded'),
('RD','Rest Day',null);

insert into sched_employees(emp_no,name,dept,position) values
('C0000001','A','RSO-Branch Manager/Pharmacist','JV-BM'),
('C0000002','B','RSO-Branch Manager/Pharmacist','BM'),
('C0000003','C','RSO-Branch Manager/Pharmacist','BM'),
('C0000004','D','RSO-JV','JV-BM'),
('C0000005','E','RSO-Branch Manager/Pharmacist','BM'),
('C0000006','F','RSO-Branch Manager/Pharmacist','BM'),
('C0000007','G','RSO-Branch Manager/Pharmacist','RX'),
('C0000008','H','RSO-Branch Manager/Pharmacist','PIC'),
('C0000009','I','RSO-Branch Manager/Pharmacist','PIC'),
('C0000010','J','RSO-Branch Manager/Pharmacist','RX'),
('C0000011','K','RSO-Branch Manager/Pharmacist','RX'),
('C0000012','L','RSO-Branch Manager/Pharmacist','RX'),
('C0000013','M','RSO-Branch Manager/Pharmacist','PIC'),
('C0000014','N','RSO-Locum Pharmacist','LCM,RX'),
('C0000015','O','RSO-Locum Pharmacist','LCM,RX'),
('C0000016','P','RSO-Locum Pharmacist','LCM,RX'),
('C0000017','Q','RSO-Locum Pharmacist','LCM,RX'),
('C0000018','R','RSO-Locum Pharmacist','LCM,RX'),
('C0000019','S','RSO-Locum Pharmacist','LCM,RX'),
('C0000020','T','RSO-Locum Pharmacist','LCM,RX'),
('C0000021','U','RSO-Locum Pharmacist','LCM,RX'),
('C0000022','V','RSO-Locum Pharmacist','LCM,RX'),
('C0000023','W','RSO-Locum Pharmacist','LCM,RX'),
('C0000024','X','RSO-Locum Pharmacist','LCM,RX');

-- FIRST ADMIN: replace with YOUR work Google email (lowercase), then run.
insert into sched_employees(emp_no,name,dept,position,email,role) values('ADMIN','Admin','Admin','ADMIN','your.name@company.com','admin');
