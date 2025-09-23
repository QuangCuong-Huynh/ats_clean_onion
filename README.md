# ats_clean_onion
Perfect 👍 — let’s refine the **README.md** to be **basic but professional**, and add:

1. **Mermaid diagrams** → requirements, architecture, service interactions.
2. **Azure Functions option** (besides AWS Lambda).

---

# 📄 Updated `README.md`

````markdown
# ATS Module Repo

🚀 **ATS (Applicant Tracking System) Module** built with **Django + DRF + MongoDB**.  
Follows **Domain-Driven Design (DDD)** and is deployable on **serverless platforms** (AWS Lambda, Azure Functions, GCP Run).  

---

## 📐 Architecture

```mermaid
graph TD
    Candidate[Candidate Service] --> Application[Application Service]
    Job[Job Requisition Service] --> Application
    Application --> Interview[Interview Service]
    Interview --> Assessment[Assessment Service]
    Assessment --> Offer[Offer Service]
    Offer --> Workflow[Workflow / Pipeline]
    User[User/IAM Adapter] -->|OIDC/JWT| Candidate
    User --> Job
    User --> Workflow
````

* **Candidate**: Applicant profiles
* **Job Requisition**: Open job positions
* **Application**: Candidate applies to job
* **Interview**: Hiring rounds
* **Assessment**: Tests & evaluations
* **Offer**: Job offers
* **Workflow**: Hiring pipeline orchestration
* **User/IAM**: Delegated authentication (Keycloak / Azure AD / Entra)

---

## 📊 Requirements Coverage

```mermaid
pie title ATS Requirements Coverage
    "Candidate Management" : 20
    "Job Requisitions" : 15
    "Applications" : 20
    "Interviews" : 15
    "Assessments" : 10
    "Offers" : 10
    "Workflow" : 5
    "IAM Integration" : 5
```

---

## ⚡ Quick Start

### Local Setup

```bash
chmod +x setup.sh
./setup.sh

source venv/bin/activate
export DJANGO_SETTINGS_MODULE=config.env.dev
python src/manage.py migrate
python src/manage.py runserver
```

API → [http://localhost:8000](http://localhost:8000)

---

## 🐳 Docker

* **Dev**:

  ```bash
  docker build --target dev -t ats-dev .
  docker run -p 8000:8000 ats-dev
  ```

* **Prod**:

  ```bash
  docker build --target prod -t ats-prod .
  docker run -p 8000:8000 ats-prod
  ```

* **docker-compose** (Django + MongoDB):

  ```bash
  docker-compose up --build
  ```

---

## ☁️ Serverless Deployment

### AWS Lambda

Each app has its own `serverless.yml` with `httpApi` triggers.
Deploy with:

```bash
serverless deploy
```

### Azure Functions

1. Install Azure Functions Core Tools:

   ```bash
   npm install -g azure-functions-core-tools@4 --unsafe-perm true
   ```

2. Init function project (Python):

   ```bash
   func init --python
   ```

3. Add HTTP trigger for each bounded context:

   ```bash
   func new --name CandidateAPI --template "HTTP trigger"
   ```

4. Update `function.json` to map routes (`/candidates`, `/jobs`, etc.).

5. Deploy to Azure:

   ```bash
   func azure functionapp publish <FunctionAppName>
   ```

---

## ✅ Testing

```bash
pytest tests/
```

---

## 📦 Tech Stack

* Django + Django REST Framework
* MongoDB (Djongo + PyMongo)
* Serverless-ready (AWS Lambda, Azure Functions, GCP Run)
* Authentication via Keycloak / Azure AD / Entra (OIDC/JWT)

---

## 📄 License

MIT License – free to use and modify.

```

---

👉 Do you want me to **expand the Azure Functions section** with a ready-to-use `function.json` and minimal `__init__.py` example for, say, the Candidate API?
```
