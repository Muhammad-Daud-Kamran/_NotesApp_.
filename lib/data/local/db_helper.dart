import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper{
  //singleton
  DBHelper._();//this is constructor it will not use outside the package .And underscore represents the privatization if it is not we can make object outside the package .and multiple instances creation will be stopped due to this.
 static final DBHelper getInstance=DBHelper._();
 //table note
  static final String tableNote="note";
  static final String col_Note_S_no="s_no";
  static final String col_Note_title="title";
  static final String col_Note_description="description";

 Database? Mydb;
 //DB open(path-> if exist open else create )
Future<Database> getdb() async {
  Mydb??=await openDB();
  return Mydb!;
  /*if(Mydb!=null){
    return Mydb!;
  }
  else{
    Mydb=await openDB();
    return Mydb!;
  }*/
}
Future<Database> openDB() async {
Directory appdir=await getApplicationDocumentsDirectory();
String dbpath=join(appdir.path,"mydatabase.db");
return await openDatabase(dbpath,onCreate:(db,version) {
//create all your tables here
db.execute("create table $tableNote($col_Note_S_no INTEGER PRIMARY KEY AUTOINCREMENT,$col_Note_title TEXT,$col_Note_description TEXT)");
// we can create n no of tables like this easily.

}, version: 1);
 }
 //All queries will come here
  //Insertion
Future<bool> AddNote({required String mtitle,required String mdescription}) async {
  var db=await getdb();
 int rowseffected=await db.insert(tableNote, {col_Note_title:mtitle,col_Note_description:mdescription});
 return rowseffected>0;

}
//reading all data from table
Future<List<Map<String, dynamic>>> GetAllNotes() async {
  var db=await getdb();
  //select * from note
  List<Map<String,dynamic>> allnotes=await db.query(tableNote);
  return allnotes;
}
//update
Future<bool> UpdateNote({required int id, required String mtitle, required String mdescription}) async {
  var db = await getdb();
  int rowseffected = await db.update(
    tableNote,
    {col_Note_title: mtitle, col_Note_description: mdescription},
    where: '$col_Note_S_no = ?',
    whereArgs: [id],
  );
  return rowseffected > 0;
}

//delete
Future<bool> DeleteNote({required int id}) async {
  var db = await getdb();
  int rowseffected = await db.delete(
    tableNote,
    where: '$col_Note_S_no = ?',
    whereArgs: [id],
  );
  return rowseffected > 0;
}


}