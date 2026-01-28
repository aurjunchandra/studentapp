import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
class Students extends StatelessWidget {
  Students({super.key});

  final CollectionReference students  = FirebaseFirestore.instance.collection('students');
  TextEditingController nameController = TextEditingController();
  TextEditingController rollController = TextEditingController();
  TextEditingController courseController = TextEditingController();


  Future<void> updateStudent(String id, bool completed) async {
    await students.doc(id).update({
      'name': nameController.text,
      'roll' : rollController.toString(),
      'course' : courseController.text,
      'completed': completed,

    });
  }

  Future<void> updateStatus(String id, bool completed) async {
    await students.doc(id).update({
      'completed': completed,
    });
  }

  Future<void> deleteStudent(String id)async {
    await students.doc(id).delete();
  }

  Future<void> addStudent()async {
    await students.add(
        {'name': nameController.text,
          'roll' : rollController.text,
          'course': courseController.text,
          'completed': false,
        }
    );
  }



  void showStudentDialog(BuildContext context, [DocumentSnapshot ? doc]){
    if(doc !=null ){
      nameController.text = doc['name'];
      rollController.text = doc['roll'];
      courseController.text=doc['course'];

    } else{
      nameController.clear();
      rollController.clear();
      courseController.clear();
    }

    showDialog(context: context, builder: (_)=>AlertDialog(
      title: Text(doc !=null ? 'Update task' : 'Add task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController ,
            decoration: InputDecoration(
              labelText: 'Student Name',
            ),
          ),
          TextField(
            controller: rollController,
            decoration: InputDecoration(
              labelText: 'Roll NO',
            ),
          ),

          TextField(
            controller: courseController,
            decoration: InputDecoration(
              labelText: 'Course Name',
            ),
          )
        ],
      ),
      actions: [
        TextButton(onPressed: (){

          Navigator.pop(context);
        }, child: Text('Cancel')),

        ElevatedButton(onPressed: (){
          doc !=null ? updateStudent(doc.id, doc['completed']) : addStudent();
          Navigator.pop(context);
        }, child: Text('Add'))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Student Information'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),

      body: StreamBuilder<QuerySnapshot>(
          stream: students.snapshots(),
          builder: (context, snapshot) {


            if(!snapshot.hasData)
              return Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;

            return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context,index){

                  final doc = docs[index];
                  return Slidable(
                    key: ValueKey(doc.id),
                    endActionPane: ActionPane(motion: DrawerMotion(), children: [
                      SlidableAction(onPressed: (_)=>deleteStudent(doc.id),

                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        icon: Icons.delete,
                        label: 'Delete',
                      ),
                    ]),

                    child: Card(
                      child: ListTile(
                        title: Text(doc['name']),
                        leading: Icon(Icons.account_circle_outlined),
                        subtitle: Text("Roll: ${doc['roll']} \n "
                            "Course: ${doc['course']}"),
                        trailing: IconButton(onPressed: (){
                          showStudentDialog(context, doc);
                        }, icon: Icon(Icons.edit)),
                      ),
                    ),
                  );
                }

            );
          }
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        onPressed: (){
          showStudentDialog(context);
        }, child: Icon(Icons.add),),
    );
  }
}
