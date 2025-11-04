import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final formkey = GlobalKey<FormState>();
  // Future สำหรับเตรียม Firebase
  final Future<FirebaseApp> firebase = Firebase.initializeApp();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: firebase,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text("Error")),
            body: Center(child: Text("${snapshot.error}")),
          );
        }

        if (snapshot.connectionState == ConnectionState.done) {
          // สร้าง reference ให้ collection 'student'
          final CollectionReference studentCollection = FirebaseFirestore
              .instance
              .collection('student');

          // Firebase เชื่อมต่อสำเร็จ ให้แสดงฟอร์ม
          return Scaffold(
            appBar: AppBar(
              title: const Text("แบบฟอร์มบันทึกคะแนนสอบ"),
              backgroundColor: const Color.fromARGB(255, 49, 224, 157),
              foregroundColor: const Color.fromARGB(255, 0, 0, 0),
              centerTitle: true,
            ),
            body: Container(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: formkey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ชื่อ
                      const Text("ชื่อ", style: TextStyle(fontSize: 20)),
                      TextFormField(
                        validator: RequiredValidator(
                          errorText: "กรุณาป้อนชื่อด้วยครับ",
                        ),
                        onSaved: (fname) {
                          myStudent.fname = fname!;
                        },
                      ),
                      const SizedBox(height: 15),

                      // นามสกุล
                      const Text("นามสกุล", style: TextStyle(fontSize: 20)),
                      TextFormField(
                        validator: RequiredValidator(
                          errorText: "กรุณาป้อนนามสกุลด้วยครับ",
                        ),
                        onSaved: (lname) {
                          myStudent.lname = lname!;
                        },
                      ),
                      const SizedBox(height: 15),

                      // อีเมล์
                      const Text("อีเมล์", style: TextStyle(fontSize: 20)),
                      TextFormField(
                        keyboardType: TextInputType.emailAddress,
                        validator: MultiValidator([
                          RequiredValidator(
                            errorText: "กรุณาป้อนอีเมล์ด้วยครับ",
                          ),
                          EmailValidator(errorText: "รูปแบบอีเมล์ไม่ถูกต้อง"),
                        ]),
                        onSaved: (email) {
                          myStudent.email = email!;
                        },
                      ),
                      const SizedBox(height: 15),

                      // คะแนน
                      const Text("คะแนน", style: TextStyle(fontSize: 20)),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        validator: MultiValidator([
                          RequiredValidator(
                            errorText: "กรุณาป้อนคะแนนด้วยครับ",
                          ),
                          PatternValidator(
                            r'^[0-9]+$',
                            errorText: "กรุณากรอกตัวเลขเท่านั้น",
                          ),
                        ]),
                        onSaved: (score) {
                          myStudent.score = score!;
                        },
                      ),
                      const SizedBox(height: 25),

                      // ปุ่มบันทึก
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            // ตรวจสอบ Validation ก่อน
                            if (formkey.currentState!.validate()) {
                              // ถ้า Validation ผ่าน บันทึกค่า (เรียก onSaved)
                              formkey.currentState?.save();

                              // เรียก Firestore เพื่อเพิ่ม document ใน collection 'student'
                              try {
                                // await เพิ่มข้อมูลลง Firestore
                                await studentCollection.add({
                                  "fname": myStudent.fname,
                                  "lname": myStudent.lname,
                                  "email": myStudent.email,
                                  "score": myStudent.score,
                                  "created_at": FieldValue.serverTimestamp(),
                                });

                                // รีเซ็ตฟอร์มและตัวแปร myStudent
                                formkey.currentState?.reset();
                                setState(() {
                                  myStudent = Student(
                                    fname: '',
                                    lname: '',
                                    email: '',
                                    score: '',
                                  );
                                });

                                // แสดง snackbar / dialog แจ้งสำเร็จ
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("บันทึกข้อมูลสำเร็จ"),
                                  ),
                                );
                              } catch (e) {
                                // เกิดข้อผิดพลาดในการบันทึก
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("เกิดข้อผิดพลาด"),
                                    content: Text(
                                      "ไม่สามารถบันทึกข้อมูลได้: $e",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("ปิด"),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            }
                          },
                          child: const Text("บันทึก"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // กำลังโหลด Firebase
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
