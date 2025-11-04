class Student {
  String fname;
  String lname;
  String email;
  String score;

  Student({
    required this.fname,
    required this.lname,
    required this.email,
    required this.score,
  });
}

// ตัวแปร global สำหรับเก็บข้อมูล Student
Student myStudent = Student(fname: '', lname: '', email: '', score: '');
