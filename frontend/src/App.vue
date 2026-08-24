<script setup>
import { computed, onMounted, ref } from "vue"

const API_URL = "http://localhost:4567/api/students"

// ============================================================
// STATE
// ============================================================

const students = ref([])
const loading = ref(false)
const error = ref("")
const success = ref("")

const showForm = ref(false)
const editingStudent = ref(null)

const searchTerm = ref("")
const selectedCourse = ref("")

const form = ref({
  name: "",
  email: "",
  age: "",
  college: "",
  course: "",
  marks: ""
})

// ============================================================
// GET STUDENTS
// ============================================================

async function fetchStudents() {
  loading.value = true
  error.value = ""

  try {
    const response = await fetch(API_URL)

    if (!response.ok) {
      throw new Error("Failed to fetch students")
    }

    students.value = await response.json()
  } catch (err) {
    error.value = err.message
  } finally {
    loading.value = false
  }
}

// ============================================================
// SEARCH + FILTER
// ============================================================

const courses = computed(() => {
  return [...new Set(
    students.value
      .map(student => student.course)
      .filter(course => course)
  )].sort()
})

const filteredStudents = computed(() => {
  return students.value.filter(student => {

    const matchesSearch =
      student.name
        .toLowerCase()
        .includes(searchTerm.value.toLowerCase())

    const matchesCourse =
      !selectedCourse.value ||
      student.course === selectedCourse.value

    return matchesSearch && matchesCourse
  })
})

// ============================================================
// FORM
// ============================================================

function resetForm() {
  form.value = {
    name: "",
    email: "",
    age: "",
    college: "",
    course: "",
    marks: ""
  }
}

function openAddForm() {
  editingStudent.value = null
  resetForm()
  error.value = ""
  success.value = ""
  showForm.value = true
}

function openEditForm(student) {
  editingStudent.value = student

  form.value = {
    name: student.name ?? "",
    email: student.email ?? "",
    age: student.age ?? "",
    college: student.college ?? "",
    course: student.course ?? "",
    marks: student.marks ?? ""
  }

  error.value = ""
  success.value = ""
  showForm.value = true
}

function closeForm() {
  showForm.value = false
  editingStudent.value = null
  resetForm()
}

// ============================================================
// CREATE
// ============================================================

async function createStudent() {

  error.value = ""
  success.value = ""

  try {

    const response = await fetch(API_URL, {
      method: "POST",

      headers: {
        "Content-Type": "application/json"
      },

      body: JSON.stringify({
        name: form.value.name,
        email: form.value.email || null,
        age: Number(form.value.age),
        college: form.value.college,
        course: form.value.course,
        marks: Number(form.value.marks)
      })
    })

    const data = await response.json()

    if (!response.ok) {
      throw new Error(
        data.errors
          ? data.errors.join(", ")
          : data.error || "Failed to create student"
      )
    }

    success.value = "Student created successfully!"

    await fetchStudents()

    closeForm()

    showTemporarySuccess("Student created successfully!")

  } catch (err) {
    error.value = err.message
  }
}

// ============================================================
// UPDATE
// ============================================================

async function updateStudent() {

  error.value = ""
  success.value = ""

  try {

    const response = await fetch(
      `${API_URL}/${editingStudent.value.id}`,
      {
        method: "PUT",

        headers: {
          "Content-Type": "application/json"
        },

        body: JSON.stringify({
          name: form.value.name,
          email: form.value.email || null,
          age: Number(form.value.age),
          college: form.value.college,
          course: form.value.course,
          marks: Number(form.value.marks)
        })
      }
    )

    const data = await response.json()

    if (!response.ok) {
      throw new Error(
        data.errors
          ? data.errors.join(", ")
          : data.error || "Failed to update student"
      )
    }

    await fetchStudents()

    closeForm()

    showTemporarySuccess("Student updated successfully!")

  } catch (err) {
    error.value = err.message
  }
}

// ============================================================
// SAVE FORM
// ============================================================

async function saveStudent() {

  if (!form.value.name.trim()) {
    error.value = "Name is required."
    return
  }

  if (!form.value.age || Number(form.value.age) <= 0) {
    error.value = "Please enter a valid age."
    return
  }

  if (
    form.value.marks === "" ||
    Number(form.value.marks) < 0 ||
    Number(form.value.marks) > 100
  ) {
    error.value = "Marks must be between 0 and 100."
    return
  }

  if (editingStudent.value) {
    await updateStudent()
  } else {
    await createStudent()
  }
}

// ============================================================
// DELETE
// ============================================================

async function deleteStudent(student) {

  const confirmed = window.confirm(
    `Are you sure you want to delete ${student.name}?`
  )

  if (!confirmed) {
    return
  }

  error.value = ""

  try {

    const response = await fetch(
      `${API_URL}/${student.id}`,
      {
        method: "DELETE"
      }
    )

    const data = await response.json()

    if (!response.ok) {
      throw new Error(data.error || "Failed to delete student")
    }

    await fetchStudents()

    showTemporarySuccess("Student deleted successfully!")

  } catch (err) {
    error.value = err.message
  }
}

// ============================================================
// SUCCESS MESSAGE
// ============================================================

function showTemporarySuccess(message) {

  success.value = message

  setTimeout(() => {
    success.value = ""
  }, 3000)
}

// ============================================================
// INITIAL LOAD
// ============================================================

onMounted(() => {
  fetchStudents()
})
</script>

<template>

  <div class="app">

    <!-- =====================================================
         HEADER
    ====================================================== -->

    <header class="header">

      <div>
        <h1>🎓 Student Manager</h1>
        <p>Vue.js + Ruby + PostgreSQL</p>
      </div>

      <button
        class="add-button"
        @click="openAddForm"
      >
        + Add Student
      </button>

    </header>


    <main class="container">

      <!-- ===================================================
           SUCCESS / ERROR
      ==================================================== -->

      <div
        v-if="success"
        class="alert success"
      >
        ✓ {{ success }}
      </div>

      <div
        v-if="error"
        class="alert error"
      >
        ⚠ {{ error }}
      </div>


      <!-- ===================================================
           SEARCH + FILTER
      ==================================================== -->

      <section class="toolbar">

        <input
          v-model="searchTerm"
          type="text"
          placeholder="🔍 Search by name..."
        />

        <select v-model="selectedCourse">

          <option value="">
            All Courses
          </option>

          <option
            v-for="course in courses"
            :key="course"
            :value="course"
          >
            {{ course }}
          </option>

        </select>

        <button
          class="refresh-button"
          @click="fetchStudents"
        >
          🔄 Refresh
        </button>

      </section>


      <!-- ===================================================
           STATS
      ==================================================== -->

      <section class="stats">

        <div class="stat-card">
          <span>Total Students</span>
          <strong>{{ students.length }}</strong>
        </div>

        <div class="stat-card">
          <span>Showing</span>
          <strong>{{ filteredStudents.length }}</strong>
        </div>

        <div class="stat-card">
          <span>Courses</span>
          <strong>{{ courses.length }}</strong>
        </div>

      </section>


      <!-- ===================================================
           LOADING
      ==================================================== -->

      <div
        v-if="loading"
        class="loading"
      >
        Loading students...
      </div>


      <!-- ===================================================
           STUDENT TABLE
      ==================================================== -->

      <section
        v-else
        class="table-container"
      >

        <table v-if="filteredStudents.length">

          <thead>

            <tr>
              <th>ID</th>
              <th>Name</th>
              <th>Email</th>
              <th>Age</th>
              <th>College</th>
              <th>Course</th>
              <th>Marks</th>
              <th>Grade</th>
              <th>Actions</th>
            </tr>

          </thead>

          <tbody>

            <tr
              v-for="student in filteredStudents"
              :key="student.id"
            >

              <td>{{ student.id }}</td>

              <td class="name">
                {{ student.name }}
              </td>

              <td>
                {{ student.email || "-" }}
              </td>

              <td>
                {{ student.age ?? "-" }}
              </td>

              <td>
                {{ student.college || "-" }}
              </td>

              <td>
                <span class="course">
                  {{ student.course || "-" }}
                </span>
              </td>

              <td>
                {{ student.marks ?? "-" }}
              </td>

              <td>

                <span
                  class="grade"
                  :class="`grade-${student.grade}`"
                >
                  {{ student.grade }}
                </span>

              </td>

              <td class="actions">

                <button
                  class="edit-button"
                  @click="openEditForm(student)"
                >
                  Edit
                </button>

                <button
                  class="delete-button"
                  @click="deleteStudent(student)"
                >
                  Delete
                </button>

              </td>

            </tr>

          </tbody>

        </table>


        <div
          v-else
          class="empty"
        >
          <h2>No students found</h2>
          <p>
            Try changing your search/filter or add a new student.
          </p>
        </div>

      </section>

    </main>


    <!-- =====================================================
         ADD / EDIT MODAL
    ====================================================== -->

    <div
      v-if="showForm"
      class="modal-overlay"
      @click.self="closeForm"
    >

      <div class="modal">

        <div class="modal-header">

          <h2>
            {{
              editingStudent
                ? "✏️ Edit Student"
                : "➕ Add Student"
            }}
          </h2>

          <button
            class="close-button"
            @click="closeForm"
          >
            ×
          </button>

        </div>


        <form @submit.prevent="saveStudent">

          <div class="form-group">

            <label>
              Name *
            </label>

            <input
              v-model="form.name"
              type="text"
              placeholder="Enter student name"
            />

          </div>


          <div class="form-group">

            <label>
              Email
            </label>

            <input
              v-model="form.email"
              type="email"
              placeholder="student@example.com"
            />

          </div>


          <div class="form-row">

            <div class="form-group">

              <label>
                Age *
              </label>

              <input
                v-model="form.age"
                type="number"
                min="1"
                placeholder="Age"
              />

            </div>


            <div class="form-group">

              <label>
                Marks *
              </label>

              <input
                v-model="form.marks"
                type="number"
                min="0"
                max="100"
                placeholder="0 - 100"
              />

            </div>

          </div>


          <div class="form-group">

            <label>
              College
            </label>

            <input
              v-model="form.college"
              type="text"
              placeholder="College name"
            />

          </div>


          <div class="form-group">

            <label>
              Course
            </label>

            <input
              v-model="form.course"
              type="text"
              placeholder="Course name"
            />

          </div>


          <div
            v-if="error"
            class="form-error"
          >
            {{ error }}
          </div>


          <div class="form-actions">

            <button
              type="button"
              class="cancel-button"
              @click="closeForm"
            >
              Cancel
            </button>

            <button
              type="submit"
              class="save-button"
            >
              {{
                editingStudent
                  ? "Update Student"
                  : "Add Student"
              }}
            </button>

          </div>

        </form>

      </div>

    </div>

  </div>

</template>


<style>

* {
  box-sizing: border-box;
}

body {
  margin: 0;
  font-family:
    Inter,
    Arial,
    Helvetica,
    sans-serif;

  background: #f4f7fb;
  color: #1e293b;
}


/* ============================================================
   HEADER
============================================================ */

.header {
  background: linear-gradient(
    135deg,
    #2563eb,
    #4f46e5
  );

  color: white;

  padding: 28px 50px;

  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header h1 {
  margin: 0 0 5px;
  font-size: 28px;
}

.header p {
  margin: 0;
  opacity: 0.85;
}


/* ============================================================
   BUTTONS
============================================================ */

button {
  border: none;
  cursor: pointer;
  font-size: 14px;
  border-radius: 7px;
  transition: 0.2s;
}

.add-button {
  background: white;
  color: #2563eb;
  padding: 11px 18px;
  font-weight: bold;
}

.add-button:hover {
  background: #eff6ff;
}

.refresh-button {
  background: #334155;
  color: white;
  padding: 11px 18px;
}

.refresh-button:hover {
  background: #1e293b;
}


/* ============================================================
   CONTAINER
============================================================ */

.container {
  max-width: 1500px;
  margin: auto;
  padding: 35px 50px;
}


/* ============================================================
   ALERTS
============================================================ */

.alert {
  padding: 13px 17px;
  border-radius: 8px;
  margin-bottom: 20px;
}

.success {
  background: #dcfce7;
  color: #166534;
}

.error {
  background: #fee2e2;
  color: #991b1b;
}


/* ============================================================
   TOOLBAR
============================================================ */

.toolbar {
  display: flex;
  gap: 12px;
  margin-bottom: 25px;
}

.toolbar input,
.toolbar select {
  padding: 11px 14px;
  border: 1px solid #cbd5e1;
  border-radius: 7px;
  background: white;
}

.toolbar input {
  flex: 1;
  max-width: 450px;
}

.toolbar select {
  min-width: 180px;
}


/* ============================================================
   STATS
============================================================ */

.stats {
  display: grid;
  grid-template-columns:
    repeat(3, 1fr);

  gap: 20px;

  margin-bottom: 25px;
}

.stat-card {
  background: white;
  padding: 20px;
  border-radius: 10px;

  box-shadow:
    0 2px 8px
    rgba(0, 0, 0, 0.06);
}

.stat-card span {
  display: block;
  color: #64748b;
  margin-bottom: 8px;
}

.stat-card strong {
  font-size: 28px;
  color: #2563eb;
}


/* ============================================================
   TABLE
============================================================ */

.table-container {
  background: white;
  border-radius: 10px;

  overflow-x: auto;

  box-shadow:
    0 2px 8px
    rgba(0, 0, 0, 0.06);
}

table {
  width: 100%;
  border-collapse: collapse;
}

th {
  background: #f8fafc;
  color: #475569;
  font-size: 13px;
  text-transform: uppercase;
}

th,
td {
  padding: 15px;
  border-bottom: 1px solid #e2e8f0;
  text-align: left;
  white-space: nowrap;
}

tbody tr:hover {
  background: #f8fafc;
}

.name {
  font-weight: 600;
}

.course {
  background: #eff6ff;
  color: #2563eb;
  padding: 5px 9px;
  border-radius: 20px;
}


/* ============================================================
   GRADES
============================================================ */

.grade {
  display: inline-block;
  min-width: 30px;
  text-align: center;
  padding: 5px 8px;
  border-radius: 5px;
  font-weight: bold;
}

.grade-A {
  background: #dcfce7;
  color: #166534;
}

.grade-B {
  background: #dbeafe;
  color: #1d4ed8;
}

.grade-C {
  background: #fef3c7;
  color: #92400e;
}

.grade-F {
  background: #fee2e2;
  color: #991b1b;
}


/* ============================================================
   ACTIONS
============================================================ */

.actions {
  display: flex;
  gap: 7px;
}

.edit-button {
  background: #dbeafe;
  color: #1d4ed8;
  padding: 7px 11px;
}

.edit-button:hover {
  background: #bfdbfe;
}

.delete-button {
  background: #fee2e2;
  color: #dc2626;
  padding: 7px 11px;
}

.delete-button:hover {
  background: #fecaca;
}


/* ============================================================
   EMPTY / LOADING
============================================================ */

.loading,
.empty {
  padding: 60px;
  text-align: center;
}

.empty h2 {
  margin-bottom: 5px;
}

.empty p {
  color: #64748b;
}


/* ============================================================
   MODAL
============================================================ */

.modal-overlay {
  position: fixed;
  inset: 0;

  background:
    rgba(15, 23, 42, 0.55);

  display: flex;
  justify-content: center;
  align-items: center;

  padding: 20px;

  z-index: 1000;
}

.modal {
  width: 100%;
  max-width: 550px;

  background: white;

  border-radius: 12px;

  box-shadow:
    0 20px 50px
    rgba(0, 0, 0, 0.25);

  padding: 25px;
}

.modal-header {
  display: flex;
  justify-content: space-between;
  align-items: center;

  margin-bottom: 20px;
}

.modal-header h2 {
  margin: 0;
}

.close-button {
  background: transparent;
  font-size: 28px;
  color: #64748b;
}

.close-button:hover {
  color: #111827;
}


/* ============================================================
   FORM
============================================================ */

.form-group {
  margin-bottom: 17px;
}

.form-group label {
  display: block;
  margin-bottom: 7px;
  font-weight: 600;
}

.form-group input {
  width: 100%;

  padding: 11px 13px;

  border: 1px solid #cbd5e1;

  border-radius: 7px;

  font-size: 14px;
}

.form-group input:focus {
  outline: none;

  border-color: #2563eb;

  box-shadow:
    0 0 0 2px
    rgba(37, 99, 235, 0.15);
}

.form-row {
  display: grid;
  grid-template-columns:
    1fr 1fr;

  gap: 15px;
}

.form-error {
  background: #fee2e2;
  color: #991b1b;

  padding: 10px;

  border-radius: 6px;

  margin-bottom: 15px;
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;

  margin-top: 25px;
}

.cancel-button {
  background: #e2e8f0;
  color: #334155;

  padding: 11px 18px;
}

.cancel-button:hover {
  background: #cbd5e1;
}

.save-button {
  background: #2563eb;
  color: white;

  padding: 11px 20px;
}

.save-button:hover {
  background: #1d4ed8;
}


/* ============================================================
   MOBILE
============================================================ */

@media (max-width: 800px) {

  .header {
    padding: 25px;
    flex-direction: column;
    align-items: flex-start;
    gap: 20px;
  }

  .container {
    padding: 25px;
  }

  .toolbar {
    flex-direction: column;
  }

  .toolbar input {
    max-width: none;
  }

  .stats {
    grid-template-columns: 1fr;
  }

}

</style>