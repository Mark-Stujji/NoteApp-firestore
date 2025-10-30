import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:loginauthwithfirebase/services/firestore.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //firestore service that we created in the firestore
  final FirestoreService firestoreService=FirestoreService();
  final TextEditingController textController= TextEditingController();

  //open notebox to add a new note
  void openNoteBox(String? docID,[String? existingNote]){
    //if we are editing,prefill the text controller
    if(existingNote!= null){
      textController.text=existingNote;
    }
    else{
      textController.clear();
    }
    showDialog(
        context: context,
        builder: (context)=>AlertDialog(
          content: TextField(
            controller: textController,
            decoration: InputDecoration(hintText: "Enter your note here "),
          ),
          actions: [
            //button to save
            ElevatedButton(
              //add a new note
          onPressed: (){

            if (docID== null){
              firestoreService.addNote(textController.text);}
            else {
              firestoreService.updateNote(
                  docID, textController.text);
            }

            //clear text
            textController.clear();

            //clear box
            Navigator.pop(context);


            },
    child:Text(docID==null?"ADD":"UPDATE"))
          ],
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueGrey,
        centerTitle: true,
        title: Text("NOTES"),
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: ()=>openNoteBox(null),
          child:Icon(Icons.add)),
      body:  StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getNotesStream(),
      builder: (context,snapshot){
          //if we have data get all the docs
        if(snapshot.hasData){
          List noteList= snapshot.data!.docs;
          //display as alist
          return ListView.builder(
            itemCount: noteList.length,
              itemBuilder: (context,index){
                //get each individual doc
                DocumentSnapshot document= noteList[index];
                String docID =document.id;
                //get note for each
                Map<String,dynamic>data =document.data()as Map<String,dynamic>;
                String noteText= data['note']??"No note found";
                //display a listtile
                return ListTile(
                  title: Text(noteText),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      //update button
                      IconButton(
                          onPressed: ()=> openNoteBox(docID,noteText),
                        icon: Icon (Icons.edit),
                                      ),
                      //delete button
                      IconButton(
                          onPressed: ()=>firestoreService.deleteNote(docID),
                          icon: Icon(Icons.delete))
                    ],
                  ),);
              });
        }
        //if there is no data return no notes
        else {
          return Text("no notes");

        }

      }),

    );
  }
}
