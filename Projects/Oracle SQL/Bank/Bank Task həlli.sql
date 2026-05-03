-- 1. customer_id = 1001 olan müştərinin son 6 ayda etdikləri əməliyyatların ümumi məbləği haqqın informasiyanı təyin edən sorğunu
--    yazın.
Select Sum(T.Amount) As Total_Amount
From Transactions T
join Accounts A On T.Account_Id = A.Account_Id
join Customers C On A.Customer_Id = C.Customer_Id
Where C.Customer_Id = 1001
  And T.Transaction_Date >= Add_Months(Sysdate, -6);
     
-- 2. Hər müştərinin hesablarında olan ümumi balansı və aktiv kredit məbləğini göstərmək:     
Select C.Customer_Id,
       Nvl(Sum(A.Balance),0) As Total_Balance,
       Nvl(Sum(Case When L.Loan_Type = 'ACTIVE' Then L.Loan_Amount Else 0 End),0) As Active_Loan_Amount
From Customers C
Left Join Accounts A On C.Customer_Id = A.Customer_Id
Left Join Loans L On C.Customer_Id = L.Customer_Id
Group By C.Customer_Id;
-- 3. Aktiv depoziti olan müştərilərin depozit və kredit məlumatlarının siyahısını çıxarmaq:  
 Select C.Customer_Id,
       D.Deposit_Id,
       D.DEPOSIT_AMOUNT As Deposit_Amount,
       L.Loan_Id,
       L.Loan_Amount As Loan_Amount,
       L.Loan_Type As Loan_Status
From Customers C
Join Deposits D On C.Customer_Id = D.Customer_Id
Left Join Loans L On C.Customer_Id = L.Customer_Id
Where D.DEPOSIT_TYPE = 'ACTIVE';        
-- 4. Hər müştərinin son 1 ildə açdığı bütün hesabları və bu hesablara görə edilən əməliyyatların ümumi məbləğini göstərmək:
Select C.Customer_Id,
       A.Account_Id,
       Nvl(Sum(T.Amount),0) As Total_Transaction_Amount
From Customers C
Join Accounts A On C.Customer_Id = A.Customer_Id
Left Join Transactions T On A.Account_Id = T.Account_Id
Where A.DATE_OPENED >= Add_Months(Sysdate, -12)
Group By C.Customer_Id, A.Account_Id; 
-- 5. Hər müştərinin son 1 ildə etdikləri əməliyyatların növlərinə görə ümumi məbləğini göstərmək: 
Select A.Customer_Id,
       T.Transaction_Type,
       Sum(T.Amount) As Total_Amount
From Transactions T
Join Accounts A On T.Account_Id = A.Account_Id
Where T.Transaction_Date >= Add_Months(Sysdate, -12)
Group By A.Customer_Id, T.Transaction_Type;
      
-- 6. Hər müştəri üçün son 6 ayda əməliyyatların ən yüksək məbləğli əməliyyatını təyin edən sorğu yazın:
Select A.Customer_Id,
       Max(T.Amount) As Max_Transaction_Amount
From Transactions T
Join Accounts A On T.Account_Id = A.Account_Id
Where T.Transaction_Date >= Add_Months(Sysdate, -6)
Group By A.Customer_Id;
-- 7. Hər müştəri üçün son 1 il ərzində hər ay üzrə ümumi balans və depozit məbləğini göstərmək üçün sorğu yazın: 
Select C.Customer_Id,
       To_Char(A.Date_Opened, 'YYYY-MM') As Month,
       Nvl(Sum(A.Balance),0) As Total_Balance,
       Nvl(Sum(D.Deposit_Amount),0) As Total_Deposit
From Customers C
Left Join Accounts A On C.Customer_Id = A.Customer_Id
Left Join Deposits D On C.Customer_Id = D.Customer_Id And D.Deposit_type = 'ACTIVE'
Where A.Date_Opened >= Add_Months(Sysdate, -12)
Group By C.Customer_Id, To_Char(A.Date_Opened, 'YYYY-MM');
-- 8. Hər müştərinin son 3 ay ərzində hər bir aya görə ən çox əməliyyat edən hesabının məbləğini göstərmək.
Select A.Customer_Id,
       To_Char(T.Transaction_Date, 'YYYY-MM') As Month,
       Max(T.Transaction_Amount) As Max_Transaction_Amount
From Transactions T
Join Account A On T.Account_Id = A.Account_Id
Where T.Transaction_Date >= Add_Months(Sysdate, -3)
Group By A.Customer_Id, To_Char(T.Transaction_Date, 'YYYY-MM');  
-- 9. Hər müştərinin son 3 ay ərzində müştərilərin ünvanlarına görə hər ay ümumi balansını və ünvanın tipini göstərmək.
Select C.Customer_Id,
       At.Type_Name As Address_Type,
       To_Char(A.Date_Opened, 'YYYY-MM') As Month,
       Sum(A.Balance) As Total_Balance
From Customers C
Join Accounts A On C.Customer_Id = A.Customer_Id
Join Address Ad On Ad.Customer_Id = A.Customer_id
Left Join Address_Type At On Ad.Type_Id = At.Type_Id
Where A.Date_Opened >= Add_Months(Sysdate, -3)
Group By C.Customer_Id, At.Type_Name, To_Char(A.Date_Opened, 'YYYY-MM');
      
-- 11. Hər müştərinin son 1 il ərzində ən çox əməliyyat edilən günü göstərmək.   
Select Account_Id,
       Transaction_Date,
       Max(Amount) As Max_Amount
From Transactions T
Where Transaction_Date >= Add_Months(Sysdate, -12)
Group By Account_Id, Transaction_Date
Having Max(Amount) = (
    Select Max(T2.Amount)
    From Transactions T2
    Where T2.Account_Id = T.Account_Id
      And T2.Transaction_Date >= Add_Months(Sysdate, -12));
                                    
-- 12. Son 6 ayda ən yüksək kredit məbləğinə sahib olan müştəri haqqında məlumatlar və kredit məbləğini göstərmək.
Select *
From Loans
Where Loan_Amount = (
    Select Max(Loan_Amount)
    From Loans
    Where Start_Date >= Add_Months(Sysdate, -6));
 
-- 13. Son 1 il ərzində hər müştəri üçün ən çox balans artımı olan ayı göstərmək.
Select *
From (
    Select Account_Id,
           To_Char(Transaction_Date,'YYYY-MM') As Month,
           Sum(Amount) As Total_Increase,
           Rank() Over (Partition By Account_Id Order By Sum(Amount) Desc) As Rnk
    From Transactions
    Where Transaction_Date >= Add_Months(Sysdate, -12)
    Group By Account_Id, To_Char(Transaction_Date,'YYYY-MM')
)
Where Rnk = 1;

-- 14. Hər müştərinin son 1 il ərzində ən çox istifadə edilən əməliyyat növlərini və həmin növlərə görə əməliyyatların sayını 
--     göstərmək.      
Select Account_Id, Transaction_Type, Type_Count
From (
    Select Account_Id,
           Transaction_Type,
           Count(*) As Type_Count,
           Rank() Over (Partition By Account_Id Order By Count(*) Desc) As Rnk
    From Transactions
    Where Transaction_Date >= Add_Months(Sysdate, -12)
    Group By Account_Id, Transaction_Type
)
Where Rnk = 1;
-- 15. Son 6 ay ərzində hər müştərinin ən uzun müddətli aktif kreditini tapmaq.
Select Customer_Id,
       Loan_Id,
       Duration_Months
From (
    Select Customer_Id,
           Loan_Id,
           MONTHS_BETWEEN(End_Date, Start_Date)/12 as Duration_Months,
           Rank() Over (Partition By Customer_Id Order By MONTHS_BETWEEN(End_Date, Start_Date)/12 Desc) As Rnk
    From Loans
    Where Start_Date >= Add_Months(Sysdate, -6)
      And Loan_Type = 'ACTIVE'
)
Where Rnk = 1;
        
-- 16. Son 1 il ərzində hər müştərinin hər ay ən çox balansı olan hesabını göstərmək.   
Select Customer_Id,
       Month,
       Account_Id,
       Max_Balance
From (
    Select Customer_Id,
           Account_Id,
           To_Char(Date_Opened,'YYYY-MM') As Month,
           Balance As Max_Balance,
           Rank() Over (Partition By Account_Id, To_Char(Date_Opened,'YYYY-MM') 
                        Order By Balance Desc) As Rnk
    From Accounts
    Where Date_Opened >= Add_Months(Sysdate, -12)
)
Where Rnk = 1;

    
   

     




  

