# IGNITEHUB — Centralized CSE Academic Resource & Learning Portal

*IGNITEHUB* is a full-stack web application built for Computer Science & Engineering (CSE) students (Semesters 1–8) to access module-wise study notes, embedded YouTube video lectures, previous year question papers, sample papers, and peer-to-peer doubt resolution in one unified platform.

---

## Key Features

* *Structured 8-Semester CSE Navigation:* Drill-down hierarchy (*Semester (1–8) → Subject → Module 1–5*) modeled for quick exam revision.
* *Integrated PDF Viewer & Downloader:* Students can preview PDF notes directly inside the browser before downloading.
* *Module-Wise Concept Video Lectures:* Curated YouTube video tutorials embedded alongside module notes for visual concept clarity.
* *Role-Based Access Control (RBAC) & Moderation:*
  * *Students* can browse, download, ask/answer doubts, and contribute new notes or video links (saved as PENDING).
  * *Admins* have a dedicated control panel to directly publish official resources or review, approve, and delete student submissions.
* *Peer-to-Peer Doubt Clearing Forum & Study Chatbot:* Relational Q&A discussion board where students and admins collaborate to solve module doubts, paired with an interactive JavaScript Study Assistant.

---

## Tech Stack

* *Backend:* Java (Jakarta Servlets, JSP, JDBC)
* *Frontend:* HTML5, CSS3, JavaScript
* *Database:* MySQL (Relational schema with foreign-key constraints)
* *Server & IDE:* Apache Tomcat 10.1, Eclipse Enterprise IDE

---

## Database Schema (ignitehub.sql)

1. users — Stores student and admin credentials with role-based permissions (STUDENT, ADMIN).
2. resources — Stores module-wise PDF metadata, YouTube embed URLs, and moderation status (PENDING, APPROVED).
3. doubts & doubt_replies — Powers the relational peer-to-peer Q&A forum.

---

## How to Run Locally

1. Clone this repository and import it into *Eclipse IDE* as a Dynamic Web Project.
2. Execute ignitehub.sql in *MySQL Workbench* to set up the database and default Admin account (admin@ignitehub.com / admin123).
3. Update your MySQL credentials in src/main/java/com/ignitehub/util/DBConnection.java.
4. Add mysql-connector-j.jar to WEB-INF/lib and run on *Apache Tomcat 10.1* (http://localhost:8080/IgniteHub/).
