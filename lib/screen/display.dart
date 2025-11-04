import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DisplayScreen extends StatefulWidget {
  const DisplayScreen({super.key});

  @override
  State<DisplayScreen> createState() => _DisplayScreenState();
}

class _DisplayScreenState extends State<DisplayScreen> {
  final _firestore = FirebaseFirestore.instance;

  Future<void> deleteStudent(String documentId) async {
    await _firestore.collection('student').doc(documentId).delete();
  }

  Future<void> showDeleteConfirmation(String documentId) async {
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('ยืนยันการลบข้อมูล'),
          content: const Text('คุณต้องการลบข้อมูลจริงๆ ใช่ไหมครับ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () async {
                await deleteStudent(documentId);
                Navigator.pop(context);
              },
              child: const Text('ลบ'),
            ),
          ],
        );
      },
    );
  }

  // ฟังก์ชันแก้ไขข้อมูล
  Future<void> showEditDialog(String documentId, Map<String, dynamic> data) async {
    final _formKey = GlobalKey<FormState>();
    String fname = data['fname'];
    String lname = data['lname'];
    String email = data['email'];
    String score = data['score'];

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('แก้ไขข้อมูลนักเรียน'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: fname,
                    decoration: const InputDecoration(labelText: 'ชื่อ'),
                    validator: (val) => val!.isEmpty ? 'กรุณาป้อนชื่อ' : null,
                    onSaved: (val) => fname = val!,
                  ),
                  TextFormField(
                    initialValue: lname,
                    decoration: const InputDecoration(labelText: 'นามสกุล'),
                    validator: (val) => val!.isEmpty ? 'กรุณาป้อนนามสกุล' : null,
                    onSaved: (val) => lname = val!,
                  ),
                  TextFormField(
                    initialValue: email,
                    decoration: const InputDecoration(labelText: 'อีเมล์'),
                    validator: (val) => val!.isEmpty ? 'กรุณาป้อนอีเมล์' : null,
                    onSaved: (val) => email = val!,
                  ),
                  TextFormField(
                    initialValue: score,
                    decoration: const InputDecoration(labelText: 'คะแนน'),
                    keyboardType: TextInputType.number,
                    validator: (val) => val!.isEmpty ? 'กรุณาป้อนคะแนน' : null,
                    onSaved: (val) => score = val!,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  await _firestore.collection('student').doc(documentId).update({
                    'fname': fname,
                    'lname': lname,
                    'email': email,
                    'score': score,
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('บันทึก'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("รายงานคะแนนสอบ")),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection("student").snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final document = snapshot.data!.docs[index];
              final data = document.data() as Map<String, dynamic>;

              return Container(
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 30,
                    child: FittedBox(child: Text(data["score"])),
                  ),
                  // กดที่ชื่อหรือ subtitle เพื่อแก้ไขข้อมูล
                  title: GestureDetector(
                    onTap: () => showEditDialog(document.id, data),
                    child: Text(data["fname"] + " " + data["lname"]),
                  ),
                  subtitle: GestureDetector(
                    onTap: () => showEditDialog(document.id, data),
                    child: Text(data["email"]),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await showDeleteConfirmation(document.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
