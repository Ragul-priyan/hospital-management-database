import random, csv, datetime, sqlite3, os
random.seed(42)
os.makedirs('data', exist_ok=True)

depts = [("Cardiology",1),("Orthopaedics",2),("General Medicine",3),("Paediatrics",4),("Neurology",5),("Gynaecology",6)]
room_types = [("General",800),("Semi-Private",1500),("Private",2800),("ICU",5000)]
first = ["Arun","Divya","Karthik","Priya","Suresh","Meena","Vignesh","Nisha","Ramesh","Lakshmi","Bala","Anitha","Gopal","Revathi","Manoj","Kavya","Sathish","Deepa","Ajith","Sangeetha"]
last = ["Kumar","R","S","M","P","V","B","N"]
cities = ["Cuddalore","Villupuram","Chennai","Pondicherry","Trichy","Salem"]

# departments
with open('data/departments.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["dept_id","dept_name"])
    for i,(n,_) in enumerate(depts,1): w.writerow([i,n])

# doctors 4 per dept
docs=[]
did=1
for i,(dn,_) in enumerate(depts,1):
    for k in range(4):
        docs.append((did, f"Dr. {random.choice(first)} {random.choice(last)}", i, random.choice([400,500,600,700])))
        did+=1
with open('data/doctors.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["doctor_id","doctor_name","dept_id","consult_fee"])
    w.writerows(docs)

# rooms: 40 rooms
rooms=[]; rid=1
for rt,rate in room_types:
    for k in range(10):
        rooms.append((rid, f"{rt[:2].upper()}{k+1:02d}", rt, rate)); rid+=1
with open('data/rooms.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["room_id","room_no","room_type","rate_per_night"])
    w.writerows(rooms)

# patients
N=2400
patients=[]
for pid in range(1,N+1):
    patients.append((pid, f"{random.choice(first)} {random.choice(last)}", random.choice(["M","F"]), random.randint(1,85), random.choice(cities)))
with open('data/patients.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["patient_id","patient_name","gender","age","city"])
    w.writerows(patients)

start=datetime.date(2025,1,1)
adm=[]; items=[]; pays=[]
item_id=1; pay_id=1
lab_tests=[("CBC",350),("X-Ray",600),("MRI",4500),("ECG",250),("Blood Sugar",120),("Urine Test",150)]
meds=[("Paracetamol",40),("Antibiotic",180),("IV Fluid",250),("Insulin",420),("Painkiller",90)]

for aid in range(1,N+1):
    pid=random.randint(1,N)
    doc=random.choice(docs)
    room=random.choice(rooms)
    admit=start+datetime.timedelta(days=random.randint(0,700))
    days=random.randint(1,12)
    disch=admit+datetime.timedelta(days=days)
    adm.append((aid,pid,doc[0],room[0],admit.isoformat(),disch.isoformat(),days))
    # line items
    items.append((item_id,aid,"Room",f"{room[2]} room x {days} night(s)",days,room[3],days*room[3])); item_id+=1
    items.append((item_id,aid,"Consultation",doc[1],1,doc[3],doc[3])); item_id+=1
    for t,price in random.sample(lab_tests, random.randint(0,3)):
        q=1; items.append((item_id,aid,"Lab",t,q,price,q*price)); item_id+=1
    for m,price in random.sample(meds, random.randint(0,2)):
        q=random.randint(1,5); items.append((item_id,aid,"Pharmacy",m,q,price,q*price)); item_id+=1
    total=sum(i[6] for i in items if i[1]==aid)
    # payments: 85% full, 15% partial/none
    r=random.random()
    if r<0.70: paid=total
    elif r<0.85: paid=round(total*random.uniform(0.4,0.9),0)
    else: paid=0
    if paid>0:
        pays.append((pay_id,aid,disch.isoformat(),paid,random.choice(["Cash","UPI","Card","Insurance"]))); pay_id+=1

with open('data/admissions.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["admission_id","patient_id","doctor_id","room_id","admit_date","discharge_date","days"])
    w.writerows(adm)
with open('data/bill_items.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["item_id","admission_id","item_type","description","qty","unit_price","amount"])
    w.writerows(items)
with open('data/payments.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(["payment_id","admission_id","paid_on","amount","mode"])
    w.writerows(pays)
print("admissions",len(adm),"items",len(items),"payments",len(pays))
