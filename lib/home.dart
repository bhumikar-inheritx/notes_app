import 'package:flutter/material.dart';
import 'package:sql_demo/sql.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  DatabaseHelper? dbRef;
  List<Map<String, dynamic>> allNotes = [];
  late final TextEditingController title;
  late final TextEditingController desc;

  @override
  void initState() {
    super.initState();
    dbRef = DatabaseHelper.getInstance;
    getNotes();
    title = TextEditingController();
    desc = TextEditingController();
  }

  @override
  void dispose() {
    super.dispose();
    title.dispose();
    desc.dispose();
  }

  void getNotes() async {
    allNotes = await dbRef!.getAllNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text("Notes")),
      body: allNotes.isNotEmpty
          ? ListView.builder(
              itemCount: allNotes.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text('${index + 1}'),
                  title: Text(
                    allNotes[index][DatabaseHelper.columnTitle],
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    allNotes[index][DatabaseHelper.columnDesc],
                    maxLines: 2,
                  ),
                  trailing: SizedBox(
                    width: 100,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) {
                                title.text =
                                    allNotes[index][DatabaseHelper.columnTitle];
                                desc.text =
                                    allNotes[index][DatabaseHelper.columnDesc];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(
                                      context,
                                    ).viewInsets.bottom,
                                  ),
                                  child: SingleChildScrollView(
                                    child: getShowBottomSheet(
                                      isUpdate: true,
                                      id:
                                          allNotes[index][DatabaseHelper
                                              .columnId],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          icon: Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () async {
                            bool check = await dbRef!.deleteNotes(
                              id: allNotes[index][DatabaseHelper.columnId],
                            );
                            if (check) {
                              getNotes();
                            }
                          },
                          icon: Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : Center(child: Text("No Notes yet")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(child: getShowBottomSheet()),
              );
            },
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget getShowBottomSheet({bool isUpdate = false, int id = 0}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15),
      child: Form(
        key: _formkey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 30,
          children: [
            Text(
              isUpdate ? "Updated Notes" : "Add Notes",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            TextFormField(
              controller: title,
              decoration: InputDecoration(
                hintText: "Enter title here",
                labelText: "Title",
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Pleas enter Title";
                }
                return null;
              },
            ),
            TextFormField(
              controller: desc,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter description here',
                labelText: "Description",
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value!.isEmpty) {
                  return "Please enter Description";
                }
                return null;
              },
            ),
            Row(
              spacing: 30,
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      side: BorderSide(width: 1),
                    ),
                    onPressed: () async {
                      if (_formkey.currentState!.validate()) {
                        bool check = isUpdate
                            ? await dbRef!.updateNotes(
                                title: title.text,
                                desc: desc.text,
                                id: id,
                              )
                            : await dbRef!.addNotes(
                                title: title.text,
                                desc: desc.text,
                              );
                        if (check) {
                          getNotes();
                        }
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Please fill all blanks")),
                        );
                      }
                      title.clear();
                      desc.clear();
                    },
                    child: Text(isUpdate ? "Update Notes" : "Add Note"),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(11),
                      ),
                      side: BorderSide(width: 1),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text("Cancel"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
