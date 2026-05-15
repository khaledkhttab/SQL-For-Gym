

GO
USE TitanGymDB;
GO

CREATE TABLE Branches (
    BranchID INT PRIMARY KEY IDENTITY(1,1),
    BranchName NVARCHAR(100) NOT NULL,
    City NVARCHAR(50),
    District NVARCHAR(50),
    Street NVARCHAR(100),
    OpeningDate DATE,
    OpenTime TIME,
    CloseTime TIME,
    [Status] NVARCHAR(20) CHECK ([Status] IN ('Active', 'Frozen', 'Closed')),
    MaxCapacity INT,
    ManagerID INT
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50),
    Salary Money,
    HireDate DATE,
    JobTitle NVARCHAR(50),
    NationalID CHAR(14) UNIQUE NOT NULL,
    BranchID INT FOREIGN KEY REFERENCES Branches(BranchID)
);


ALTER TABLE Branches 
ADD CONSTRAINT FK_Branch_Manager FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID);


CREATE TABLE Trainers (
    TrainerID INT PRIMARY KEY FOREIGN KEY REFERENCES Employees(EmployeeID),
    Specilization NVARCHAR(50),
    Certification NVARCHAR(MAX),
    Rating DECIMAL(2, 1) DEFAULT 0.0,
    PersonalTrainingPrice Money
);


CREATE TABLE Trainer_Specializations (
    TrainerID INT FOREIGN KEY REFERENCES Trainers(TrainerID),
    Specialization NVARCHAR(50),
    PRIMARY KEY (TrainerID, Specialization)
);


CREATE TABLE Members (
    MemberID INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    NationalID CHAR(14) UNIQUE NOT NULL,
    Gender NVARCHAR(10) CHECK (Gender IN ('Male', 'Female')),
    BirthDate DATE NOT NULL,
    Age AS (DATEDIFF(YEAR, BirthDate, GETDATE())), 
    PhoneNumber NVARCHAR(11) UNIQUE,
    JoinDate DATE DEFAULT GETDATE(),
    MembershipDurationDays AS (DATEDIFF(DAY, JoinDate, GETDATE())),
    HomeBranchID INT FOREIGN KEY REFERENCES Branches(BranchID)
);

CREATE TABLE Member_Allowed_Branches (
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID),
    BranchID INT FOREIGN KEY REFERENCES Branches(BranchID),
    AccessGrantedDate DATE DEFAULT GETDATE(),
    PRIMARY KEY (MemberID, BranchID)
);


CREATE TABLE Gym_Subscriptions (
    GymSubID INT PRIMARY KEY IDENTITY(1,1),
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID),
    PlanName NVARCHAR(50), 
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    OriginalPrice DECIMAL(10, 2),
    DiscountAmount DECIMAL(10, 2) DEFAULT 0,
   
    FinalPrice AS (OriginalPrice - DiscountAmount),
    PaymentMethod NVARCHAR(20) CHECK (PaymentMethod IN ('Cash', 'Visa', 'App')),
    [Status] NVARCHAR(20) CHECK ([Status] IN ('Yes','No'))
);


CREATE TABLE PT_Subscriptions (
    PT_SubID INT PRIMARY KEY IDENTITY(1,1),
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID),
    TrainerID INT FOREIGN KEY REFERENCES Trainers(TrainerID),
    SessionsPackage INT, -- ????? 12 ???
    PricePerSession DECIMAL(10, 2),
    TotalAmount AS (SessionsPackage * PricePerSession),
    TrainerCommission DECIMAL(10, 2),
    PaymentDate DATE DEFAULT GETDATE()
);

CREATE TABLE Member_Trainers_Assignment (
    AssignmentID INT PRIMARY KEY IDENTITY(1,1),
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID),
    TrainerID INT FOREIGN KEY REFERENCES Trainers(TrainerID),
    TrainingBranchID INT FOREIGN KEY REFERENCES Branches(BranchID),
    StartDate DATE,
    EndDate DATE,
    SessionsCount INT,
    [Status] NVARCHAR(20) DEFAULT 'Active'
);


CREATE TABLE Group_Classes (
    ClassID INT PRIMARY KEY IDENTITY(1,1),
    ClassName NVARCHAR(50),
    TrainerID INT FOREIGN KEY REFERENCES Trainers(TrainerID),
    BranchID INT FOREIGN KEY REFERENCES Branches(BranchID),
    ClassDate DATE,
    StartTime TIME,
    EndTime TIME,
    MaxCapacity INT,
    [Status] NVARCHAR(20) DEFAULT 'Scheduled'
);


CREATE TABLE Class_Registrations (
    RegistrationID INT PRIMARY KEY IDENTITY(1,1),
    ClassID INT FOREIGN KEY REFERENCES Group_Classes(ClassID),
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID),
    BookingDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Equipment (
    EquipID INT PRIMARY KEY IDENTITY(1,1),
    [Name] NVARCHAR(100),
    Brand NVARCHAR(50),
    Category NVARCHAR(50) CHECK (Category IN ('Cardio', 'Strength', 'Accessories')),
    PurchaseDate DATE,
    [Status] NVARCHAR(20) CHECK ([Status] IN ('Working', 'Out of Order', 'Under Repair')),
    BranchID INT FOREIGN KEY REFERENCES Branches(BranchID)
);

CREATE TABLE Maintenance (
    MaintenanceID INT PRIMARY KEY IDENTITY(1,1),
    EquipID INT FOREIGN KEY REFERENCES Equipment(EquipID),
    IssueDescription NVARCHAR(MAX),
    MaintenanceDate DATE,
    Cost DECIMAL(10, 2),
    TechnicianName NVARCHAR(100),
    NextServiceDate DATE
);

CREATE TABLE Check_ins (
    CheckInID INT PRIMARY KEY IDENTITY(1,1),
    MemberID INT FOREIGN KEY REFERENCES Members(MemberID),
    BranchID INT FOREIGN KEY REFERENCES Branches(BranchID),
    CheckInTime DATETIME DEFAULT GETDATE()
);



-- =========================
-- Sample Data for Branches
-- =========================
INSERT INTO Branches 
(BranchName, City, District, Street, OpeningDate, OpenTime, CloseTime, Status, MaxCapacity)
VALUES
('Titan Downtown', 'Cairo', 'Nasr City', 'Street 1', '2020-01-10', '06:00', '23:00', 'Active', 300),
('Titan Giza', 'Giza', 'Dokki', 'Street 2', '2021-03-15', '07:00', '22:00', 'Active', 250),
('Titan Alex', 'Alexandria', 'Smouha', 'Street 3', '2019-07-20', '06:00', '23:30', 'Active', 280),
('Titan Mansoura', 'Dakahlia', 'Mansoura', 'Street 4', '2022-05-01', '08:00', '22:00', 'Frozen', 200),
('Titan Tanta', 'Gharbia', 'Tanta', 'Street 5', '2021-11-11', '06:30', '23:00', 'Active', 220),
('Titan Maadi', 'Cairo', 'Maadi', 'Street 6', '2020-09-09', '06:00', '00:00', 'Active', 350),
('Titan Haram', 'Giza', 'Haram', 'Street 7', '2023-01-01', '07:00', '23:00', 'Active', 260),
('Titan Zagazig', 'Sharqia', 'Zagazig', 'Street 8', '2018-12-12', '06:00', '22:00', 'Closed', 180),
('Titan Assiut', 'Assiut', 'Assiut', 'Street 9', '2022-08-18', '07:00', '23:00', 'Active', 210),
('Titan Luxor', 'Luxor', 'Luxor', 'Street 10', '2021-06-06', '06:00', '22:30', 'Active', 240);

-- =========================
-- Employees
-- =========================
INSERT INTO Employees
(FirstName, LastName, Salary, HireDate, JobTitle, NationalID, BranchID)
VALUES
('Ahmed', 'Ali', 12000, '2020-02-01', 'Manager', '30101010101010', 1),
('Mohamed', 'Hassan', 9000, '2021-01-15', 'Trainer', '30101010101011', 1),
('Sara', 'Khaled', 8500, '2022-04-12', 'Receptionist', '30101010101012', 2),
('Omar', 'Mahmoud', 9500, '2020-07-07', 'Trainer', '30101010101013', 2),
('Nour', 'Samy', 11000, '2019-03-03', 'Manager', '30101010101014', 3),
('Youssef', 'Adel', 8700, '2021-09-09', 'Trainer', '30101010101015', 4),
('Mona', 'Tarek', 7500, '2023-01-01', 'Receptionist', '30101010101016', 5),
('Karim', 'Mostafa', 9300, '2020-10-10', 'Trainer', '30101010101017', 6),
('Laila', 'Hany', 10000, '2018-06-06', 'Manager', '30101010101018', 7),
('Hassan', 'Fathy', 8800, '2022-11-11', 'Trainer', '30101010101019', 8);

-- =========================
-- Update Managers
-- =========================
UPDATE Branches SET ManagerID = 1 WHERE BranchID = 1;
UPDATE Branches SET ManagerID = 5 WHERE BranchID = 3;
UPDATE Branches SET ManagerID = 9 WHERE BranchID = 7;

-- =========================
-- Trainers
-- =========================
INSERT INTO Trainers
(TrainerID, Specilization, Certification, Rating, PersonalTrainingPrice)
VALUES
(2, 'Bodybuilding', 'ACE Certified', 4.5, 300),
(4, 'CrossFit', 'CrossFit Level 1', 4.2, 350),
(6, 'Fitness', 'NASM Certified', 4.0, 250),
(8, 'Powerlifting', 'ISSA Certified', 4.8, 400),
(10, 'Cardio', 'Fitness Diploma', 4.1, 280);

-- =========================
-- Trainer Specializations
-- =========================
INSERT INTO Trainer_Specializations
VALUES
(2, 'Muscle Gain'),
(2, 'Weight Loss'),
(4, 'CrossFit'),
(6, 'Functional Training'),
(8, 'Powerlifting'),
(10, 'Cardio'),
(4, 'HIIT'),
(6, 'Fitness'),
(8, 'Strength'),
(10, 'Fat Burn');

-- =========================
-- Members
-- =========================
INSERT INTO Members
(FirstName, LastName, NationalID, Gender, BirthDate, PhoneNumber, HomeBranchID)
VALUES
('Ali', 'Ahmed', '30202020202020', 'Male', '2000-05-01', '01000000001', 1),
('Mariam', 'Omar', '30202020202021', 'Female', '1999-03-12', '01000000002', 2),
('Khaled', 'Samy', '30202020202022', 'Male', '2001-07-15', '01000000003', 3),
('Nadine', 'Hany', '30202020202023', 'Female', '1998-09-20', '01000000004', 4),
('Yara', 'Ali', '30202020202024', 'Female', '2002-11-11', '01000000005', 5),
('Mostafa', 'Tarek', '30202020202025', 'Male', '1997-04-18', '01000000006', 6),
('Salma', 'Hassan', '30202020202026', 'Female', '2003-08-22', '01000000007', 7),
('Ibrahim', 'Maher', '30202020202027', 'Male', '1996-02-14', '01000000008', 8),
('Farah', 'Nabil', '30202020202028', 'Female', '2000-10-10', '01000000009', 9),
('Adel', 'Fouad', '30202020202029', 'Male', '1995-01-01', '01000000010', 10);

-- =========================
-- Member Allowed Branches
-- =========================
INSERT INTO Member_Allowed_Branches
(MemberID, BranchID)
VALUES
(1,2),(2,3),(3,4),(4,5),(5,6),
(6,7),(7,8),(8,9),(9,10),(10,1);

-- =========================
-- Gym Subscriptions
-- =========================
INSERT INTO Gym_Subscriptions
(MemberID, PlanName, StartDate, EndDate, OriginalPrice, DiscountAmount, PaymentMethod, Status)
VALUES
(1,'Monthly','2026-01-01','2026-02-01',1000,100,'Cash','Yes'),
(2,'3-Months','2026-01-01','2026-04-01',2500,200,'Visa','Yes'),
(3,'Annual','2026-01-01','2027-01-01',8000,500,'App','Yes'),
(4,'VIP','2026-02-01','2027-02-01',12000,1000,'Visa','Yes'),
(5,'Monthly','2026-03-01','2026-04-01',1000,0,'Cash','No'),
(6,'3-Months','2026-01-15','2026-04-15',2500,150,'App','Yes'),
(7,'Annual','2026-02-01','2027-02-01',8500,500,'Visa','Yes'),
(8,'Monthly','2026-03-01','2026-04-01',1000,50,'Cash','Yes'),
(9,'VIP','2026-01-10','2027-01-10',15000,2000,'Visa','Yes'),
(10,'Monthly','2026-04-01','2026-05-01',1000,0,'App','No');

-- =========================
-- PT Subscriptions
-- =========================
INSERT INTO PT_Subscriptions
(MemberID, TrainerID, SessionsPackage, PricePerSession, TrainerCommission)
VALUES
(1,2,12,300,1000),
(2,4,10,350,1200),
(3,6,15,250,900),
(4,8,20,400,1500),
(5,10,8,280,700),
(6,2,12,300,1000),
(7,4,10,350,1200),
(8,6,15,250,900),
(9,8,20,400,1500),
(10,10,8,280,700);

-- =========================
-- Member Trainer Assignment
-- =========================
INSERT INTO Member_Trainers_Assignment
(MemberID, TrainerID, TrainingBranchID, StartDate, EndDate, SessionsCount, Status)
VALUES
(1,2,1,'2026-01-01','2026-02-01',12,'Active'),
(2,4,2,'2026-01-05','2026-03-01',10,'Active'),
(3,6,4,'2026-02-01','2026-04-01',15,'Completed'),
(4,8,6,'2026-01-10','2026-05-01',20,'Active'),
(5,10,8,'2026-03-01','2026-04-01',8,'Cancelled'),
(6,2,1,'2026-02-15','2026-03-15',12,'Active'),
(7,4,2,'2026-01-01','2026-03-01',10,'Completed'),
(8,6,4,'2026-02-01','2026-05-01',15,'Active'),
(9,8,6,'2026-01-20','2026-06-01',20,'Active'),
(10,10,8,'2026-04-01','2026-05-01',8,'Pending');

-- =========================
-- Group Classes
-- =========================
INSERT INTO Group_Classes
(ClassName, TrainerID, BranchID, ClassDate, StartTime, EndTime, MaxCapacity, Status)
VALUES
('Yoga',2,1,'2026-05-01','10:00','11:00',20,'Scheduled'),
('CrossFit',4,2,'2026-05-02','12:00','13:00',15,'Scheduled'),
('HIIT',6,4,'2026-05-03','14:00','15:00',25,'Completed'),
('Powerlifting',8,6,'2026-05-04','16:00','17:00',10,'Scheduled'),
('Cardio Blast',10,8,'2026-05-05','18:00','19:00',30,'Cancelled'),
('Fitness',2,1,'2026-05-06','09:00','10:00',20,'Scheduled'),
('Strength',4,2,'2026-05-07','11:00','12:00',18,'Scheduled'),
('Zumba',6,4,'2026-05-08','13:00','14:00',22,'Scheduled'),
('Fat Burn',8,6,'2026-05-09','15:00','16:00',16,'Completed'),
('Boxing',10,8,'2026-05-10','17:00','18:00',12,'Scheduled');

-- =========================
-- Class Registrations
-- =========================
INSERT INTO Class_Registrations
(ClassID, MemberID)
VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),
(6,6),(7,7),(8,8),(9,9),(10,10);

-- =========================
-- Equipment
-- =========================
INSERT INTO Equipment
(Name, Brand, Category, PurchaseDate, Status, BranchID)
VALUES
('Treadmill X1','Technogym','Cardio','2022-01-01','Working',1),
('Bench Press','Hammer','Strength','2021-05-01','Working',2),
('Dumbbells','Rogue','Accessories','2020-03-03','Working',3),
('Bike Pro','LifeFitness','Cardio','2022-07-07','Under Repair',4),
('Smith Machine','BodySolid','Strength','2019-09-09','Working',5),
('Resistance Bands','Nike','Accessories','2023-01-01','Working',6),
('Elliptical','Technogym','Cardio','2021-02-02','Out of Order',7),
('Leg Press','Hammer','Strength','2020-04-04','Working',8),
('Kettlebells','Rogue','Accessories','2022-06-06','Working',9),
('Row Machine','Concept2','Cardio','2021-08-08','Working',10);

-- =========================
-- Maintenance
-- =========================
INSERT INTO Maintenance
(EquipID, IssueDescription, MaintenanceDate, Cost, TechnicianName, NextServiceDate)
VALUES
(1,'Belt replacement','2026-01-01',500,'Tech A','2026-07-01'),
(2,'Loose screws','2026-01-05',200,'Tech B','2026-07-05'),
(3,'Handle repair','2026-01-10',150,'Tech C','2026-07-10'),
(4,'Motor issue','2026-01-15',1000,'Tech D','2026-07-15'),
(5,'Cable replacement','2026-01-20',300,'Tech E','2026-07-20'),
(6,'Band damage','2026-01-25',100,'Tech F','2026-07-25'),
(7,'Screen issue','2026-02-01',700,'Tech G','2026-08-01'),
(8,'Seat repair','2026-02-05',250,'Tech H','2026-08-05'),
(9,'Weight calibration','2026-02-10',180,'Tech I','2026-08-10'),
(10,'Chain repair','2026-02-15',400,'Tech J','2026-08-15');

-- =========================
-- Check Ins
-- =========================
INSERT INTO Check_ins
(MemberID, BranchID)
VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),
(6,6),(7,7),(8,8),(9,9),(10,10);
