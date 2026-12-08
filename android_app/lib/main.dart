import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xls;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_render_maintained/pdf_render_maintained.dart' as pdf_renderer;
import 'package:telephony/telephony.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';

const green=Color(0xFF075C43), darkGreen=Color(0xFF063B2E), mint=Color(0xFFE6F5ED), bg=Color(0xFFF4F7F5), ink=Color(0xFF17231E);
final fmt=NumberFormat.currency(locale:'en_IN',symbol:'₹',decimalDigits:2);
final dateFmt=DateFormat('dd MMM yyyy');

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
 // Debug APKs use the App Check debug provider for local/sideloaded testing.
 // Release builds use Play Integrity, registered in Firebase Console.
 await FirebaseAppCheck.instance.activate(
   androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
 );
 runApp(const NexoraApp());
}
class NexoraApp extends StatelessWidget {
 const NexoraApp({super.key});
 @override Widget build(BuildContext c)=>MaterialApp(title:'Nexora Finance Manager',debugShowCheckedModeBanner:false,theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:green),scaffoldBackgroundColor:bg,appBarTheme:const AppBarTheme(backgroundColor:bg,foregroundColor:Color(0xFF17231E),elevation:0)),home:const AuthGate());
}
class Txn {
 Txn({this.id='',required this.title,required this.amount,required this.date,required this.income,required this.category,this.ledger='Personal Expenses',this.note='',this.source='Manual',this.categorySource='Manual',this.aiConfidence=1.0,this.aiSuggestedCategory='',this.needsReview=false});
 String id,title,category,ledger,note,source,categorySource,aiSuggestedCategory; double amount,aiConfidence; DateTime date; bool income,needsReview;
 Map<String,dynamic> map()=>{'title':title,'amount':amount,'date':Timestamp.fromDate(date),'income':income,'category':category,'ledger':ledger,'note':note,'source':source,'categorySource':categorySource,'aiConfidence':aiConfidence,'aiSuggestedCategory':aiSuggestedCategory,'needsReview':needsReview,'updatedAt':FieldValue.serverTimestamp()};
 factory Txn.doc(DocumentSnapshot<Map<String,dynamic>> d){final m=d.data()??{}; final dt=m['date']; return Txn(id:d.id,title:(m['title']??'Transaction').toString(),amount:(m['amount'] as num? ?? 0).toDouble(),date:dt is Timestamp?dt.toDate():DateTime.now(),income:m['income']==true,category:(m['category']??'Other').toString(),ledger:(m['ledger']??'Personal Expenses').toString(),note:(m['note']??'').toString(),source:(m['source']??'Manual').toString(),categorySource:(m['categorySource']??'Manual').toString(),aiConfidence:(m['aiConfidence'] as num? ?? 1).toDouble(),aiSuggestedCategory:(m['aiSuggestedCategory']??'').toString(),needsReview:m['needsReview']==true);}
}
class AuthGate extends StatelessWidget {
 const AuthGate({super.key});
 @override Widget build(BuildContext c)=>StreamBuilder<User?>(stream:FirebaseAuth.instance.authStateChanges(),builder:(c,s){if(s.connectionState==ConnectionState.waiting)return const Scaffold(body:Center(child:CircularProgressIndicator()));return s.data==null?const LoginScreen():Home(user:s.data!);});
}
class LoginScreen extends StatefulWidget {const LoginScreen({super.key}); @override State<LoginScreen> createState()=>_LoginState();}
class _LoginState extends State<LoginScreen>{
 final email=TextEditingController(),pass=TextEditingController(),name=TextEditingController(); bool register=false,busy=false; String error='';
 Future<void> submit() async {setState(() { busy=true; error=''; }); try {if(register){final u=await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.text.trim(),password:pass.text); if(name.text.trim().isNotEmpty) await u.user?.updateDisplayName(name.text.trim()); await u.user?.sendEmailVerification(); await FirebaseFirestore.instance.collection('users').doc(u.user!.uid).set({'email':email.text.trim(),'displayName':name.text.trim(),'createdAt':FieldValue.serverTimestamp()},SetOptions(merge:true));}else{await FirebaseAuth.instance.signInWithEmailAndPassword(email:email.text.trim(),password:pass.text);}}on FirebaseAuthException catch(e){error=e.message??e.code;}catch(e){error='Firebase setup error. Check configuration and internet.';}if(mounted)setState(()=>busy=false);}
 Future<void> reset() async {if(email.text.trim().isEmpty){setState(()=>error='Enter your email first.');return;}try{await FirebaseAuth.instance.sendPasswordResetEmail(email:email.text.trim());setState(()=>error='Password reset email sent.');}catch(e){setState(()=>error='Could not send reset email.');}}
 @override Widget build(BuildContext c)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Container(height:72,width:72,alignment:Alignment.center,decoration:BoxDecoration(gradient:const LinearGradient(colors:[darkGreen,green]),borderRadius:BorderRadius.circular(22)),child:const Text('N',style:TextStyle(color:Colors.white,fontSize:40,fontWeight:FontWeight.w900)),),const SizedBox(height:20),const Text('Nexora Finance',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900)),const Text('Your finances. Simplified. Smarter.'),const SizedBox(height:26),Text(register?'Create your account':'Welcome back',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800)),if(register)TextField(controller:name,decoration:const InputDecoration(labelText:'Name')),const SizedBox(height:10),TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Email')),const SizedBox(height:10),TextField(controller:pass,obscureText:true,decoration:const InputDecoration(labelText:'Password')),if(error.isNotEmpty)Padding(padding:const EdgeInsets.all(8),child:Text(error,style:const TextStyle(color:green))),const SizedBox(height:12),FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:green,padding:const EdgeInsets.all(15)),child:Text(busy?'Please wait…':register?'Create account':'Sign in')),if(!register)TextButton(onPressed:reset,child:const Text('Forgot password?')),TextButton(onPressed:()=>setState(() { register=!register; error=''; }),child:Text(register?'Already registered? Sign in':'Create a new account'))]))))));
}
class Home extends StatefulWidget {const Home({super.key,required this.user}); final User user; @override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home>{
 int tab=0; String search='',filter='All';
 final Telephony smsApi = Telephony.instance;
 bool smsTrackingEnabled = false;
 DateTime? reportStart, reportEnd;
 @override void initState(){super.initState(); FirebaseFirestore.instance.collection('users').doc(widget.user.uid).collection('categories').snapshots().listen((snapshot){ if(!mounted)return; final custom=snapshot.docs.map((d)=>(d.data()['name']??'').toString()).where((v)=>v.trim().isNotEmpty); setState(()=>categories={...categories,...custom}.toList()); }); }

 Future<void> enableSmsTracking() async {
  // Show a prominent in-app disclosure and obtain affirmative consent before requesting SMS access.
  final consent = await showDialog<bool>(
   context: context,
   barrierDismissible: false,
   builder: (ctx) => AlertDialog(
    title: const Text('Before enabling SMS tracking'),
    content: const SingleChildScrollView(child: Text(
     'Nexora will read SMS messages on this device to look for bank transaction alerts. Message text is processed on this device by the current parser. When a transaction is recognised, Nexora saves derived details such as amount, date, title/category and the SMS sender address to your account in Firebase. The app is not designed to upload the full SMS body. Detection may be incomplete or incorrect, so review every entry. SMS tracking is optional. Choose Continue only if you agree.',
    )),
    actions: [
     TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
     TextButton(onPressed: () async {
      await launchUrl(Uri.parse('https://rohitfcg123-arch.github.io/nexora-finance-manager/privacy-policy.html'), mode: LaunchMode.externalApplication);
     }, child: const Text('Privacy policy')),
     FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
    ],
   ),
  );
  if (consent != true || !mounted) return;
  try {
   final granted = await smsApi.requestPhoneAndSmsPermissions ?? false;
   if (!granted) { snack('SMS permission was not granted. Tracking remains off.'); return; }
   smsApi.listenIncomingSms(onNewMessage: (SmsMessage message) async { await saveBankSms(message); }, listenInBackground: false);
   setState(() => smsTrackingEnabled = true);
   final messages = await smsApi.getInboxSms(columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE]);
   var imported = 0;
   for (final message in messages) { if (await saveBankSms(message)) imported++; }
   snack('SMS tracking enabled. Imported $imported detected transactions. New bank SMS will be checked while Nexora is open.');
  } catch (e) { snack('Could not enable SMS tracking: $e'); }
 }

 Future<bool> saveBankSms(SmsMessage message) async {
  final body = (message.body ?? '').trim();
  if (body.isEmpty) return false;
  final lower = body.toLowerCase();
  if (RegExp(r'\botp\b|one.time.password|verification code|do not share|never share').hasMatch(lower)) return false;
  final debit = RegExp(r'debited|spent|withdrawn|paid|purchase|sent|payment of').hasMatch(lower);
  final credit = RegExp(r'credited|received|deposited|refund|cashback|salary credited').hasMatch(lower);
  if (debit == credit) return false;
  final amountMatch = RegExp(r'(?:inr|rs\.?|₹)\s*([0-9,]+(?:\.[0-9]{1,2})?)', caseSensitive: false).firstMatch(body)
      ?? RegExp(r'(?:amount|amt)\s*[:=-]?\s*([0-9,]+(?:\.[0-9]{1,2})?)', caseSensitive: false).firstMatch(body);
  if (amountMatch == null) return false;
  final amount = double.tryParse(amountMatch.group(1)!.replaceAll(',', ''));
  if (amount == null || amount <= 0) return false;
  final date = DateTime.fromMillisecondsSinceEpoch(message.date ?? DateTime.now().millisecondsSinceEpoch);
  final address = message.address ?? 'bank';
  final fingerprint = '$address|${message.date ?? 0}|$body';
  final id = 'sms_${base64Url.encode(utf8.encode(fingerprint)).replaceAll('=', '').substring(0, 28)}';
  final merchantMatch = RegExp(r'(?:at|to|from)\s+([A-Za-z0-9 .&_-]{2,40})', caseSensitive: false).firstMatch(body);
  final title = merchantMatch?.group(1)?.trim() ?? (credit ? 'Bank credit' : 'Bank debit');
  try {
   await ref.doc(id).set(Txn(id:id,title:title,amount:amount,date:date,income:credit,category:autoCat(title,credit),ledger:credit?'Income Account':'Personal Expenses',note:'SMS sender: $address',source:'Bank SMS').map(), SetOptions(merge:true));
   return true;
  } catch (_) { return false; }
 }
 CollectionReference<Map<String,dynamic>> get ref=>FirebaseFirestore.instance.collection('users').doc(widget.user.uid).collection('transactions');
 List<String> categories=['Food & Dining','Groceries','Shopping','Travel & Transport','Fuel','Rent','Utilities','EMI & Loan','Salary / Income','Refund / Cashback','Interest Income','Bank Charges','Cash Withdrawal','Transfer','Health','Education','Entertainment','Subscriptions','Business Expense','Other','Review Required'];
 final ledgers=['Personal Expenses','Office Expenses','Business Expenses','Bank Account','Income Account'];
 String autoCat(String n,bool income){if(income)return 'Salary / Income';final s=n.toLowerCase();if(RegExp(r'amazon|flipkart|myntra').hasMatch(s))return 'Shopping';if(RegExp(r'swiggy|zomato|restaurant|cafe|food').hasMatch(s))return 'Food & Dining';if(RegExp(r'uber|ola|irctc|petrol|fuel|flight').hasMatch(s))return 'Travel';if(RegExp(r'electricity|broadband|mobile bill|water bill').hasMatch(s))return 'Utilities';if(RegExp(r'bank charge|atm fee').hasMatch(s))return 'Bank Charges';return 'Other';}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Row(children:[Container(width:38,height:38,alignment:Alignment.center,decoration:BoxDecoration(color:green,borderRadius:BorderRadius.circular(12)),child:const Text('N',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:22)),),const SizedBox(width:10),const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Nexora',style:TextStyle(fontWeight:FontWeight.w900)),Text('FINANCE MANAGER',style:TextStyle(fontSize:9,letterSpacing:1.1))])]),actions:[IconButton(onPressed:importFile,icon:const Icon(Icons.upload_file)),IconButton(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout))]),body:IndexedStack(index:tab,children:[dashboard(),transactions(),reports(),settings()]),floatingActionButton:tab<2?FloatingActionButton.extended(backgroundColor:green,foregroundColor:Colors.white,onPressed:()=>edit(),icon:const Icon(Icons.add),label:const Text('Add transaction')):null,bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),backgroundColor:Colors.white,indicatorColor:mint,destinations:const[NavigationDestination(icon:Icon(Icons.home_outlined),label:'Home'),NavigationDestination(icon:Icon(Icons.receipt_long_outlined),label:'Transactions'),NavigationDestination(icon:Icon(Icons.pie_chart_outline),label:'Reports'),NavigationDestination(icon:Icon(Icons.settings_outlined),label:'Settings')]));
 Widget dashboard()=>StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
  stream:ref.orderBy('date',descending:true).limit(300).snapshots(),
  builder:(c,s){
   final list=(s.data?.docs??[]).map(Txn.doc).toList();
   final inc=list.where((t)=>t.income).fold<double>(0,(a,t)=>a+t.amount);
   final exp=list.where((t)=>!t.income).fold<double>(0,(a,t)=>a+t.amount);
   return ListView(
    padding:const EdgeInsets.all(16),
    children:[
     Container(
      padding:const EdgeInsets.all(20),
      decoration:BoxDecoration(gradient:const LinearGradient(colors:[darkGreen,green]),borderRadius:BorderRadius.circular(24)),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('TOTAL CASH FLOW',style:TextStyle(color:Colors.white70,letterSpacing:1)),
       const SizedBox(height:10),
       Text(fmt.format(inc-exp),style:const TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.w900)),
       const SizedBox(height:18),
       Row(children:[
        Expanded(child:Text('Income\n${fmt.format(inc)}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700))),
        Expanded(child:Text('Expenses\n${fmt.format(exp)}',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700))),
       ]),
      ]),
     ),
     const SizedBox(height:14),
     Row(children:[
      Expanded(child:quick('Manual entry',Icons.add_circle_outline,()=>edit())),
      const SizedBox(width:8),
      Expanded(child:quick('Import statement',Icons.upload_file,importFile)),
      const SizedBox(width:8),
      Expanded(child:quick('Reports',Icons.pie_chart_outline,()=>setState(()=>tab=2))),
     ]),
     const SizedBox(height:8),
     Row(children:[Expanded(child:quick('AI PDF Reader',Icons.auto_awesome,analyzePdfWithAi))]),
     const SizedBox(height:20),
     title('Recent transactions','View all',()=>setState(()=>tab=1)),
     if(s.hasError) const Text('Firestore error: check that rules are published.')
     else if(list.isEmpty) const Text('No transactions yet. Add a transaction or import a statement.')
     else ...list.take(8).map((t)=>tile(t)),
    ],
   );
  },
 );
 Widget quick(String label,IconData icon,VoidCallback onTap)=>Expanded(child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.white,border:Border.all(color:const Color(0xFFE1E9E4)),borderRadius:BorderRadius.circular(15)),child:Column(children:[Icon(icon,color:green,size:27),const SizedBox(height:6),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700))]))));
 Widget title(String t,String action,VoidCallback cb)=>Row(children:[Expanded(child:Text(t,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900))),TextButton(onPressed:cb,child:Text(action))]);
 Widget tile(Txn t)=>Card(color:Colors.white,elevation:0,child:ListTile(onTap:()=>edit(t),leading:CircleAvatar(backgroundColor:t.income?mint:const Color(0xFFFFF1E7),child:Icon(t.income?Icons.south_west:Icons.north_east,color:t.income?green:Colors.deepOrange)),title:Text(t.title,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(t.category+' • '+DateFormat('dd MMM').format(t.date)+' • '+t.source+(t.categorySource.startsWith('AI')?' • AI '+(t.aiConfidence*100).round().toString()+'%':'')+(t.needsReview?' • Review'+(t.aiSuggestedCategory.isNotEmpty?' (suggested '+t.aiSuggestedCategory+')':''):''),style:const TextStyle(fontSize:10,color:Colors.blueGrey)),trailing:Text((t.income?'+':'−')+fmt.format(t.amount),style:TextStyle(fontWeight:FontWeight.w800,color:t.income?green:ink))));
 Widget transactions()=>StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:ref.orderBy('date',descending:true).limit(500).snapshots(),builder:(c,s){final list=(s.data?.docs??[]).map(Txn.doc).where((t)=>(filter=='All'||(filter=='Income'?t.income:!t.income))&&(t.title+' '+t.category+' '+t.note).toLowerCase().contains(search.toLowerCase())).toList();return ListView(padding:const EdgeInsets.all(16),children:[const Text('Transactions',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900)),const SizedBox(height:10),TextField(onChanged:(v)=>setState(()=>search=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search transactions')),Wrap(spacing:8,children:['All','Expense','Income'].map((v)=>ChoiceChip(label:Text(v),selected:filter==v,onSelected:(_)=>setState(()=>filter=v))).toList()),...list.map(tile)]);});
 Widget reports()=>StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:ref.orderBy('date',descending:true).limit(500).snapshots(),builder:(c,s){
  final all=(s.data?.docs??[]).map(Txn.doc).toList();
  final list=all.where((t)=>(reportStart==null||!t.date.isBefore(DateTime(reportStart!.year,reportStart!.month,reportStart!.day)))&&(reportEnd==null||t.date.isBefore(DateTime(reportEnd!.year,reportEnd!.month,reportEnd!.day).add(const Duration(days:1))))).toList();
  final inc=list.where((t)=>t.income).fold<double>(0,(a,t)=>a+t.amount);
  final exp=list.where((t)=>!t.income).fold<double>(0,(a,t)=>a+t.amount);
  final totals=<String,double>{};for(final t in list.where((t)=>!t.income)){totals[t.category]=(totals[t.category]??0)+t.amount;}
  final entries=totals.entries.toList()..sort((a,b)=>b.value.compareTo(a.value));
  return ListView(padding:const EdgeInsets.all(16),children:[
   const Text('Reports & analytics',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
   Wrap(spacing:8,runSpacing:8,children:[
    OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:reportStart??DateTime.now(),firstDate:DateTime(2000),lastDate:DateTime.now().add(const Duration(days:365)));if(d!=null)setState(()=>reportStart=d);},icon:const Icon(Icons.calendar_month),label:Text(reportStart==null?'Start date':dateFmt.format(reportStart!))),
    OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:reportEnd??DateTime.now(),firstDate:reportStart??DateTime(2000),lastDate:DateTime.now().add(const Duration(days:365)));if(d!=null)setState(()=>reportEnd=d);},icon:const Icon(Icons.event),label:Text(reportEnd==null?'End date':dateFmt.format(reportEnd!))),
    TextButton.icon(onPressed:()=>setState((){reportStart=null;reportEnd=null;}),icon:const Icon(Icons.clear),label:const Text('Clear dates')),
   ]),
   Text('Transactions in selected period: '+list.length.toString()),
   Wrap(spacing:8,children:[FilledButton.icon(onPressed:()=>exportReport(list),icon:const Icon(Icons.picture_as_pdf),label:const Text('Download PDF')),OutlinedButton.icon(onPressed:()=>exportCsvReport(list),icon:const Icon(Icons.download),label:const Text('Download CSV'))]),
   Text('Income: '+fmt.format(inc)),Text('Expenses: '+fmt.format(exp)),Text('Net: '+fmt.format(inc-exp)),
   const SizedBox(height:18),const Text('Expenses by category',style:TextStyle(fontWeight:FontWeight.w800)),
   ...entries.map((e)=>ListTile(title:Text(e.key),subtitle:LinearProgressIndicator(value:exp==0?0:e.value/exp,color:green,backgroundColor:mint),trailing:Text(fmt.format(e.value)))),
  ]);
 });
  Widget settings() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      ListTile(leading: const Icon(Icons.person), title: Text(widget.user.email ?? ''), subtitle: const Text('Signed in with Firebase')),
      ListTile(leading: const Icon(Icons.upload_file), title: const Text('Import bank statement'), subtitle: const Text('PDF, scanned PDF, CSV, XLS, XLSX — support depends on file format'), onTap: importFile),
      ListTile(
        leading: const Icon(Icons.privacy_tip_outlined),
        title: const Text('Privacy policy'),
        subtitle: const Text('How account, transaction and optional SMS data are handled'),
        trailing: const Icon(Icons.open_in_new),
        onTap: () async {
          final uri = Uri.parse('https://rohitfcg123-arch.github.io/nexora-finance-manager/privacy-policy.html');
          final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (!opened && mounted) snack('Could not open the privacy policy. Visit the link from the app website.');
        },
      ),
      ListTile(leading: const Icon(Icons.category_outlined), title: const Text('Custom categories'), subtitle: const Text('Create categories for transactions and reports'), trailing: const Icon(Icons.chevron_right), onTap: manageCategories),
      ListTile(
        leading: const Icon(Icons.sms_outlined),
        title: const Text('Bank SMS tracking'),
        subtitle: Text(smsTrackingEnabled ? 'Enabled while app is open • incoming bank SMS detected' : 'Off • scans existing SMS after permission'),
        trailing: FilledButton(onPressed: smsTrackingEnabled ? null : enableSmsTracking, child: Text(smsTrackingEnabled ? 'Enabled' : 'Enable')),
      ),
      ListTile(
        leading: const Icon(Icons.account_balance),
        title: const Text('Automatic bank connection'),
        subtitle: const Text('Not connected yet • requires an authorised data provider'),
        trailing: const Icon(Icons.info_outline),
        onTap: () => showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Automatic bank connection'),
            content: const Text('This feature is not active yet. Direct transaction fetching requires a secure backend integration with an eligible Account Aggregator / financial-data provider, user consent, and business onboarding. Never enter or store your bank password, UPI PIN, or OTP in Nexora. Until integration is approved and configured, import your statement manually.'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
          ),
        ),
      ),
      ListTile(leading: const Icon(Icons.logout), title: const Text('Sign out'), onTap: () => FirebaseAuth.instance.signOut()),
      const Text('Cloud sync is active for this signed-in user. PDF extraction is best-effort; verify imported amounts and dates before relying on reports.'),
    ],
  );
  
Future<void> edit([Txn? old])async{final titleC=TextEditingController(text:old?.title??''),amountC=TextEditingController(text:old==null?'':old.amount.toString()),noteC=TextEditingController(text:old?.note??'');bool income=old?.income??false;String cat=old?.category??'Other',ledger=old?.ledger??'Personal Expenses';DateTime date=old?.date??DateTime.now();final cats={...categories,cat}.toList(),accounts={...ledgers,ledger}.toList();await showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.white,builder:(ctx)=>StatefulBuilder(builder:(ctx,ss)=>Padding(padding:EdgeInsets.fromLTRB(18,18,18,MediaQuery.of(ctx).viewInsets.bottom+18),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(old==null?'Add transaction':'Edit transaction',style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:12),SegmentedButton<bool>(segments:const[ButtonSegment(value:false,label:Text('Expense')),ButtonSegment(value:true,label:Text('Income'))],selected:{income},onSelectionChanged:(v)=>ss(()=>income=v.first)),const SizedBox(height:10),TextField(controller:amountC,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Amount (₹)')),const SizedBox(height:10),TextField(controller:titleC,decoration:const InputDecoration(labelText:'Merchant / description')),ListTile(contentPadding:EdgeInsets.zero,title:const Text('Date'),subtitle:Text(dateFmt.format(date)),trailing:const Icon(Icons.calendar_month),onTap:()async{final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime(2000),lastDate:DateTime.now().add(const Duration(days:365)));if(d!=null)ss(()=>date=d);}),DropdownButtonFormField<String>(value:cat,decoration:const InputDecoration(labelText:'Category'),items:cats.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>ss(()=>cat=v??cat)),const SizedBox(height:10),DropdownButtonFormField<String>(value:ledger,decoration:const InputDecoration(labelText:'Account / ledger'),items:accounts.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>ss(()=>ledger=v??ledger)),const SizedBox(height:10),TextField(controller:noteC,decoration:const InputDecoration(labelText:'Note (optional)')),const SizedBox(height:14),SizedBox(width:double.infinity,child:FilledButton(onPressed:()async{final amount=double.tryParse(amountC.text.replaceAll(',',''));if(amount==null||amount<=0||titleC.text.trim().isEmpty){snack('Enter valid amount and description.');return;}final tx=Txn(id:old?.id??DateTime.now().microsecondsSinceEpoch.toString(),title:titleC.text.trim(),amount:amount,date:date,income:income,category:cat,ledger:ledger,note:noteC.text.trim(),source:old?.source??'Manual');try{await ref.doc(tx.id).set(tx.map(),SetOptions(merge:true));if(ctx.mounted)Navigator.pop(ctx);snack('Saved to Firebase.');}catch(e){snack('Save failed. Check Firestore rules and internet.');}},child:const Text('Save transaction'))),if(old!=null)TextButton(onPressed:()async{await ref.doc(old.id).delete();if(ctx.mounted)Navigator.pop(ctx);},child:const Text('Delete transaction'))])))));}

   Future<String> extractScannedPdfText(Uint8List bytes) async {
    final temporaryDirectory = await getTemporaryDirectory();
    final document = await pdf_renderer.PdfDocument.openData(bytes);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final text = StringBuffer();
    try {
      for (var pageNumber = 1; pageNumber <= document.pageCount; pageNumber++) {
        final page = await document.getPage(pageNumber);
        try {
          final renderWidth = page.width > 800 ? 1600 : (page.width * 2).round();
          final renderHeight = (page.height * renderWidth / page.width).round();
          final renderedImage = await page.render(
            width: renderWidth,
            height: renderHeight,
          );
          final imagePath = '${temporaryDirectory.path}/nexora_ocr_$pageNumber.png';
          final imageFile = File(imagePath);
          final raster = await renderedImage.createImageIfNotAvailable();
          try {
            final pngBytes = await raster.toByteData(format: ui.ImageByteFormat.png);
            if (pngBytes == null) throw Exception('Could not encode an OCR page image.');
            await imageFile.writeAsBytes(pngBytes.buffer.asUint8List(), flush: true);
          } finally {
            raster.dispose();
          }
          try {
            final recognized = await recognizer.processImage(
              InputImage.fromFilePath(imagePath),
            );
            text.writeln(recognized.text);
          } finally {
            if (await imageFile.exists()) await imageFile.delete();
          }
        } finally {
          // PdfPage objects are owned by the document and are released on dispose.
        }
      }
    } finally {
      await recognizer.close();
      await document.dispose();
    }
    return text.toString();
  }

Future<void> analyzePdfWithAi() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;
    final file = picked.files.single;
    final bytes = file.bytes;
    if (bytes == null) { snack('Could not read PDF.'); return; }
    if (bytes.length > 18 * 1024 * 1024) {
      snack('PDF is too large for direct AI analysis. Please choose a PDF under 18 MB.');
      return;
    }
    final question = TextEditingController(
      text: 'Read this PDF carefully. Summarize its contents. If it is a bank statement, identify the statement period, opening and closing balance if present, total debit and credit if available, and important transactions. Do not guess missing values; clearly flag uncertain data.',
    );
    var loading = false;
    var answer = '';
    String? error;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: Text('AI PDF Reader — ${file.name}'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ask Gemini to read this PDF. The selected document is sent online to Google Gemini for analysis. Avoid uploading PDFs containing information you do not want processed by an AI service.'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: question,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'What should AI read or find?', border: OutlineInputBorder()),
                  ),
                  if (loading) ...[
                    const SizedBox(height: 16),
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 8),
                    const Text('AI is reading the PDF…'),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                  if (answer.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('AI result', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SelectableText(answer),
                    const SizedBox(height: 8),
                    const Text('Verify figures against the original PDF before making financial decisions.', style: TextStyle(fontSize: 12, color: Colors.deepOrange)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: loading ? null : () => Navigator.pop(dialogContext), child: const Text('Close')),
            FilledButton.icon(
              onPressed: loading ? null : () async {
                if (question.text.trim().isEmpty) {
                  refresh(() => error = 'Enter what you want AI to find.');
                  return;
                }
                refresh(() { loading = true; error = null; });
                try {
                  final model = FirebaseAI.googleAI().generativeModel(model: 'gemini-3.8-flash');
                  final response = await model.generateContent([
                    Content.multi([
                      InlineDataPart('application/pdf', bytes),
                      TextPart(question.text.trim()),
                    ]),
                  ]);
                  final resultText = response.text?.trim();
                  if (resultText == null || resultText.isEmpty) {
                    throw Exception('AI returned an empty response. Try a different question or PDF.');
                  }
                  refresh(() { answer = resultText; loading = false; });
                } catch (e) {
                  refresh(() {
                    loading = false;
                    error = 'AI could not read this PDF. Check Firebase AI Logic setup, internet connection, and try again. Details: $e';
                  });
                }
              },
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Read with AI'),
            ),
          ],
        ),
      ),
    );
    question.dispose();
  }


  Future<bool> askAiStatementExtractionConsent() async {
    final consent = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AI reading for this PDF'),
        content: const Text(
          'The normal PDF parser could not reliably identify the transaction table. To try AI extraction, Nexora will send extracted PDF text (which can include account details, transaction descriptions, dates and balances) to Google Gemini through Firebase AI Logic. The PDF file itself is not uploaded by this fallback. Gemini will also categorise the extracted transactions. This may expose sensitive financial information to the AI service. Continue only if you consent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel import'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Send extracted text'),
          ),
        ],
      ),
    );
    return consent == true;
  }

  Future<List<Txn>> extractTransactionsFromStatementTextWithAi(
    String statementText,
  ) async {
    if (statementText.trim().isEmpty) {
      throw Exception('No readable PDF text was available for AI extraction.');
    }
    if (statementText.length > 100000) {
      throw Exception('This statement contains too much text for safe AI fallback. Try a shorter statement or split it by period.');
    }

    final model = FirebaseAI.googleAI().generativeModel(model: 'gemini-3.8-flash');
    final lines = statementText.split(RegExp(r'\r?\n'));
    final chunks = <String>[];
    var buffer = StringBuffer();
    for (final line in lines) {
      if (buffer.length + line.length > 9000 && buffer.length > 0) {
        chunks.add(buffer.toString());
        buffer = StringBuffer();
      }
      buffer.writeln(line);
    }
    if (buffer.length > 0) chunks.add(buffer.toString());

    final found = <String, Txn>{};
    for (var chunkIndex = 0; chunkIndex < chunks.length; chunkIndex++) {
      final prompt = '''
Read this extracted bank-statement text and extract ONLY transaction rows that are clearly present.
Do not include opening/closing balances, summary totals, limits, account numbers, card numbers, UPI IDs, or statement metadata as transactions.
Do not invent missing dates, amounts, narrations or debit/credit direction. Skip rows if the transaction amount or date is unclear.
Return ONLY a JSON array. Each object must be:
{"date":"DD/MM/YYYY","narration":"transaction description","type":"debit or credit","amount":123.45}
Amounts must be positive numbers. Keep the original transaction narration concise. Do not return a balance field.
If this text chunk has no clear transaction rows, return [].
Statement text chunk ${chunkIndex + 1} of ${chunks.length}:
${chunks[chunkIndex]}
''';
      final response = await model.generateContent([
        Content.multi([TextPart(prompt)]),
      ]);
      final raw = response.text?.trim() ?? '';
      final first = raw.indexOf('[');
      final last = raw.lastIndexOf(']');
      if (first < 0 || last <= first) {
        throw Exception('AI could not return structured transaction rows. Try a clearer statement.');
      }
      final decoded = jsonDecode(raw.substring(first, last + 1));
      if (decoded is! List) {
        throw Exception('AI extraction response was not a transaction list.');
      }
      for (final item in decoded) {
        if (item is! Map) continue;
        final narration = (item['narration'] ?? '').toString().trim();
        final rawDate = (item['date'] ?? '').toString().trim();
        final rawType = (item['type'] ?? '').toString().toLowerCase();
        final rawAmount = item['amount'];
        final amount = rawAmount is num
            ? rawAmount.toDouble()
            : double.tryParse(rawAmount.toString().replaceAll(',', ''));
        if (narration.isEmpty || amount == null || amount <= 0) continue;
        final income = rawType == 'credit' || rawType == 'cr';
        if (!income && rawType != 'debit' && rawType != 'dr') continue;

        DateTime? date;
        for (final pattern in ['dd/MM/yyyy','dd-MM-yyyy','dd.MM.yyyy','d/M/yy','yyyy-MM-dd','dd MMM yyyy']) {
          try {
            date = DateFormat(pattern).parseStrict(rawDate);
            break;
          } catch (_) {}
        }
        if (date == null) continue;

        final normalized = narration.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
        final fingerprint = '${DateFormat('yyyy-MM-dd').format(date)}|$normalized|${amount.toStringAsFixed(2)}|$income';
        final encodedId = base64Url.encode(utf8.encode(fingerprint)).replaceAll('=', '');
        final id = 'stmt_${encodedId.substring(0, encodedId.length > 180 ? 180 : encodedId.length)}';
        found.putIfAbsent(
          id,
          () => Txn(
            id: id,
            title: narration,
            amount: amount,
            date: date!,
            income: income,
            category: 'Review Required',
            ledger: income ? 'Income Account' : 'Personal Expenses',
            source: 'AI PDF extraction',
            categorySource: 'AI extraction',
            aiConfidence: 0.0,
            needsReview: true,
          ),
        );
      }
    }
    if (found.isEmpty) {
      throw Exception('AI could not identify reliable transaction rows in this PDF.');
    }
    return found.values.toList();
  }

Future<bool> categorizeTransactionsWithAi(List<Txn> items) async {
    if (items.isEmpty) return true;
    final allowed = <String>{
      ...categories,
      'Food & Dining','Groceries','Shopping','Travel & Transport','Fuel',
      'Rent','Utilities','EMI & Loan','Salary / Income','Refund / Cashback',
      'Interest Income','Bank Charges','Cash Withdrawal','Transfer','Health',
      'Education','Entertainment','Subscriptions','Business Expense','Other',
      'Review Required',
    }.toList();
    final model = FirebaseAI.googleAI().generativeModel(model: 'gemini-3.8-flash');
    var allBatchesSucceeded = true;

    for (var start = 0; start < items.length; start += 20) {
      final batch = items.skip(start).take(20).toList();
      final payload = <Map<String, dynamic>>[];
      for (var i = 0; i < batch.length; i++) {
        final tx = batch[i];
        // Mask likely account/reference identifiers before sending narration to AI.
        final safeNarration = tx.title
            .replaceAll(RegExp(r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b', caseSensitive: false), '[identifier]')
            .replaceAll(RegExp(r'\b\d{8,}\b'), '[number]');
        payload.add({
          'index': i,
          'date': DateFormat('yyyy-MM-dd').format(tx.date),
          'type': tx.income ? 'credit' : 'debit',
          'amount': tx.amount,
          'narration': safeNarration,
        });
      }

      final prompt = '''
You are a careful bank-statement transaction categoriser.
Classify each transaction using its narration, fixed debit/credit type, and amount.
Do not invent or modify transaction facts. Do not change debit/credit direction.
Treat transfers between the user's own accounts as Transfer, not spending.
Treat loan/EMI payments as EMI & Loan; cash withdrawals as Cash Withdrawal.
Choose exactly one category from this allowed list: ${allowed.join(', ')}.
For uncertain transactions choose Review Required and confidence below 0.70.
Return ONLY a valid JSON array. Each item must have:
{"index":0,"category":"one allowed category","confidence":0.0}
No markdown fences, explanation, extra keys, or text outside the JSON array.
Transactions:
${jsonEncode(payload)}
''';

      try {
        final response = await model.generateContent([
          Content.multi([TextPart(prompt)]),
        ]);
        final raw = response.text?.trim() ?? '';
        final first = raw.indexOf('[');
        final last = raw.lastIndexOf(']');
        if (first < 0 || last <= first) {
          throw Exception('AI response was not a JSON array.');
        }
        final decoded = jsonDecode(raw.substring(first, last + 1));
        if (decoded is! List) throw Exception('AI response format was invalid.');
        final byIndex = <int, Map<String, dynamic>>{};
        for (final item in decoded) {
          if (item is! Map) continue;
          final index = item['index'];
          if (index is int && index >= 0 && index < batch.length) {
            byIndex[index] = Map<String, dynamic>.from(item);
          }
        }

        for (var i = 0; i < batch.length; i++) {
          final tx = batch[i];
          final result = byIndex[i];
          final rawCategory = result?['category']?.toString().trim() ?? '';
          final category = allowed.firstWhere(
            (value) => value.toLowerCase() == rawCategory.toLowerCase(),
            orElse: () => 'Review Required',
          );
          final rawConfidence = result?['confidence'];
          final confidence = rawConfidence is num
              ? rawConfidence.toDouble().clamp(0.0, 1.0).toDouble()
              : 0.0;
          tx.aiConfidence = confidence;
          tx.aiSuggestedCategory = category;
          tx.categorySource = 'AI';
          tx.needsReview = confidence < 0.70 ||
              category == 'Review Required' ||
              result == null;
          tx.category = tx.needsReview ? 'Review Required' : category;
          tx.ledger = tx.income ? 'Income Account' : 'Personal Expenses';
        }
      } catch (e) {
        allBatchesSucceeded = false;
        for (final tx in batch) {
          tx.categorySource = 'Rule fallback';
          tx.aiConfidence = 0.0;
          tx.aiSuggestedCategory = '';
          tx.needsReview = true;
          tx.category = autoCat(tx.title, tx.income);
          if (tx.category == 'Other') tx.category = 'Review Required';
          tx.ledger = tx.income ? 'Income Account' : 'Personal Expenses';
        }
      }
    }
    return allBatchesSucceeded;
  }

  Future<bool?> askAiCategorisationConsent() async {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AI transaction categorisation'),
        content: const Text(
          'Nexora will send extracted transaction date, debit/credit type, amount and a partially redacted narration to Google Gemini through Firebase AI Logic. The original statement file is not sent for this categorisation step. Transaction descriptions can still contain personal information. Choose Use AI only if you consent. You can import using basic rules instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Use basic rules'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Use AI'),
          ),
        ],
      ),
    );
  }

  void applyFallbackClassification(List<Txn> items) {
    for (final tx in items) {
      tx.category = autoCat(tx.title, tx.income);
      tx.categorySource = 'Rule fallback';
      tx.aiConfidence = 0.0;
      tx.aiSuggestedCategory = '';
      tx.needsReview = tx.category == 'Other';
      if (tx.needsReview) tx.category = 'Review Required';
      tx.ledger = tx.income ? 'Income Account' : 'Personal Expenses';
    }
  }

Future<void> importFile() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xls', 'xlsx', 'pdf'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;

    final file = picked.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      snack('Could not read file.');
      return;
    }

    try {
      List<List<dynamic>> rows;
      var extractedStatementText = '';
      var aiExtractionUsed = false;
      final ext = (file.extension ?? '').toLowerCase();
      if (ext == 'csv') {
        rows = const CsvToListConverter(
          shouldParseNumbers: false,
          allowInvalid: true,
        ).convert(utf8.decode(bytes, allowMalformed: true));
      } else if (ext == 'xls' || ext == 'xlsx') {
        final book = xls.Excel.decodeBytes(bytes);
        if (book.tables.isEmpty) throw Exception('No worksheet found.');
        rows = book.tables.values.first!.rows
            .map((r) => r.map((cell) => cell?.value?.toString() ?? '').toList())
            .toList();
      } else if (ext == 'pdf') {
        var extractedText = '';
        final pdf = PdfDocument(inputBytes: bytes);
        try {
          extractedText = PdfTextExtractor(pdf).extractText(layoutText: true);
        } finally {
          pdf.dispose();
        }
        if (extractedText.trim().length < 80) {
          // OCR uses the picked bytes directly; a filesystem path is not required.
          extractedText = await extractScannedPdfText(bytes);
        }
        extractedStatementText = extractedText;
        rows = parsePdf(extractedText);
      } else {
        throw Exception('Unsupported file');
      }

      List<Txn> parsed;
      try {
        parsed = parseRows(rows);
      } catch (_) {
        parsed = [];
      }
      if (parsed.isEmpty && ext == 'pdf' && extractedStatementText.trim().isNotEmpty) {
        final extractionConsent = await askAiStatementExtractionConsent();
        if (!mounted) return;
        if (!extractionConsent) return;
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const AlertDialog(
            content: Row(
              children: [
                SizedBox(width: 24, height: 24, child: CircularProgressIndicator()),
                SizedBox(width: 16),
                Expanded(child: Text('Gemini is reading the statement and extracting transactions…')),
              ],
            ),
          ),
        );
        try {
          parsed = await extractTransactionsFromStatementTextWithAi(extractedStatementText);
          aiExtractionUsed = true;
        } finally {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
        }
      }
      if (parsed.isEmpty) {
        throw Exception(
          'No transactions detected. Check the statement format or try a clearer PDF.',
        );
      }
      if (!mounted) return;

      final useAi = aiExtractionUsed ? true : await askAiCategorisationConsent();
      if (!mounted) return;
      if (useAi == true) {
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const AlertDialog(
            content: Row(
              children: [
                SizedBox(width: 24, height: 24, child: CircularProgressIndicator()),
                SizedBox(width: 16),
                Expanded(child: Text('Gemini is categorising your transactions…')),
              ],
            ),
          ),
        );
        var aiSucceeded = false;
        try {
          aiSucceeded = await categorizeTransactionsWithAi(parsed);
        } finally {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
        }
        if (!aiSucceeded && mounted) {
          snack('Some AI batches could not be processed. Those transactions are marked for review.');
        }
      } else {
        applyFallbackClassification(parsed);
      }

      final existingIds = <String>{};
      for (var i = 0; i < parsed.length; i += 30) {
        final ids = parsed.skip(i).take(30).map((t) => t.id).toList();
        final snapshot = await ref.where(FieldPath.documentId, whereIn: ids).get();
        existingIds.addAll(snapshot.docs.map((d) => d.id));
      }

      final duplicates = parsed.where((t) => existingIds.contains(t.id)).length;
      final fresh = parsed.where((t) => !existingIds.contains(t.id)).toList();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Import review: ${parsed.length} transactions'),
          content: SizedBox(
            width: 320,
            height: 390,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New: ${fresh.length} • Already imported: ${duplicates}'),
                const SizedBox(height: 8),
                const Text('Check dates and amounts before confirming.'),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: parsed.take(40).map<Widget>((t) {
                      final duplicate = existingIds.contains(t.id);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          duplicate ? Icons.check_circle_outline : Icons.receipt_long,
                          color: duplicate ? Colors.orange : green,
                        ),
                        title: Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${dateFmt.format(t.date)} • ${t.income ? 'Credit' : 'Debit'} • ${t.category} • ${t.categorySource == 'AI' ? 'AI ${(t.aiConfidence * 100).round()}%' : t.categorySource}${t.needsReview ? ' • REVIEW${t.aiSuggestedCategory.isNotEmpty ? ' (suggested ${t.aiSuggestedCategory})' : ''}' : ''}',
                        ),
                        trailing: Text(fmt.format(t.amount)),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(fresh.isEmpty ? 'Done' : 'Import ${fresh.length}'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;
      if (fresh.isEmpty) {
        snack('No new transactions to import. Duplicates were skipped.');
        return;
      }

      var added = 0;
      for (var i = 0; i < fresh.length; i += 400) {
        final batch = FirebaseFirestore.instance.batch();
        for (final transaction in fresh.skip(i).take(400)) {
          transaction.source = 'Statement: ${file.name}';
          batch.set(ref.doc(transaction.id), transaction.map());
          added++;
        }
        await batch.commit();
      }
      snack('Imported ${added} new transactions; skipped ${duplicates} duplicates. Verify statement totals.');
    } catch (e) {
      snack('Import failed: ${e.toString().replaceFirst('Exception: ', '')}');
    }
  }


 Future<void> exportCsvReport(List<Txn> transactions) async {
  try {
   final rows=<List<dynamic>>[['Date','Description','Type','Amount','Category','Ledger','Note','Source'], ...transactions.map((t)=>[DateFormat('yyyy-MM-dd').format(t.date),t.title,t.income?'Income':'Expense',t.amount,t.category,t.ledger,t.note,t.source])];
   final bytes=Uint8List.fromList(const ListToCsvConverter().convert(rows).codeUnits);
   final path=await FilePicker.platform.saveFile(fileName:'Nexora_Transactions.csv',bytes:bytes,type:FileType.custom,allowedExtensions:['csv']);
   if(path==null){snack('CSV export cancelled.');return;} snack('CSV report exported.');
  } catch(e) { snack('CSV export failed: $e'); }
 }

 Future<void> manageCategories() async {
  final controller=TextEditingController();
  await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Add custom category'),content:TextField(controller:controller,autofocus:true,decoration:const InputDecoration(labelText:'Category name')),actions:[
   TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
   FilledButton(onPressed:()async{final name=controller.text.trim();if(name.isEmpty)return;try{await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).collection('categories').doc(base64Url.encode(utf8.encode(name.toLowerCase())).replaceAll('=','')).set({'name':name,'createdAt':FieldValue.serverTimestamp()});if(!categories.contains(name))setState(()=>categories.add(name));if(ctx.mounted)Navigator.pop(ctx);snack('Category added.');}catch(e){snack('Could not save category. Check Firestore rules.');}},child:const Text('Add category'))
  ]));
 }

 Future<void> exportReport(List<Txn> transactions) async {
  final sorted=[...transactions]..sort((a,b)=>a.date.compareTo(b.date));
  final income=sorted.where((t)=>t.income).fold<double>(0,(sum,t)=>sum+t.amount);
  final expenses=sorted.where((t)=>!t.income).fold<double>(0,(sum,t)=>sum+t.amount);
  final document=PdfDocument();
  try {
   var page=document.pages.add();
   final titleFont=PdfStandardFont(PdfFontFamily.helvetica,18,style:PdfFontStyle.bold);
   final headingFont=PdfStandardFont(PdfFontFamily.helvetica,12,style:PdfFontStyle.bold);
   final bodyFont=PdfStandardFont(PdfFontFamily.helvetica,9);
   var y=24.0;
   page.graphics.drawString('Nexora Finance Manager',titleFont,bounds:Rect.fromLTWH(24,y,520,28));
   y+=32;
   page.graphics.drawString('Account statement tracking report',headingFont,bounds:Rect.fromLTWH(24,y,520,20));
   y+=24;
   page.graphics.drawString('Generated: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',bodyFont,bounds:Rect.fromLTWH(24,y,520,16));
   y+=24;
   page.graphics.drawString('Transactions: ${sorted.length}    Income: ${fmt.format(income)}    Expenses: ${fmt.format(expenses)}    Net: ${fmt.format(income-expenses)}',bodyFont,bounds:Rect.fromLTWH(24,y,540,20));
   y+=30;
   void drawHeader(PdfPage target,double top){
    target.graphics.drawString('Date',headingFont,bounds:Rect.fromLTWH(24,top,65,18));
    target.graphics.drawString('Description',headingFont,bounds:Rect.fromLTWH(92,top,210,18));
    target.graphics.drawString('Type',headingFont,bounds:Rect.fromLTWH(308,top,52,18));
    target.graphics.drawString('Category',headingFont,bounds:Rect.fromLTWH(364,top,90,18));
    target.graphics.drawString('Amount',headingFont,bounds:Rect.fromLTWH(458,top,90,18));
   }
   drawHeader(page,y); y+=20;
   for(final tx in sorted){
    if(y>760){
     page=document.pages.add();
     y=24;
     page.graphics.drawString('Nexora Finance Manager — continued',headingFont,bounds:Rect.fromLTWH(24,y,520,20));
     y+=26; drawHeader(page,y); y+=20;
    }
    page.graphics.drawString(dateFmt.format(tx.date),bodyFont,bounds:Rect.fromLTWH(24,y,65,16));
    page.graphics.drawString(tx.title.length>32?'${tx.title.substring(0,29)}...':tx.title,bodyFont,bounds:Rect.fromLTWH(92,y,210,16));
    page.graphics.drawString(tx.income?'Credit':'Debit',bodyFont,bounds:Rect.fromLTWH(308,y,52,16));
    page.graphics.drawString(tx.category.length>14?'${tx.category.substring(0,11)}...':tx.category,bodyFont,bounds:Rect.fromLTWH(364,y,90,16));
    page.graphics.drawString(fmt.format(tx.amount),bodyFont,bounds:Rect.fromLTWH(458,y,90,16));
    y+=17;
   }
   final bytes=Uint8List.fromList(document.saveSync());
   final path=await FilePicker.platform.saveFile(fileName:'Nexora_Finance_Report.pdf',bytes:bytes,type:FileType.custom,allowedExtensions:['pdf']);
   if(path==null){snack('PDF export cancelled.');return;}
   snack('PDF report saved successfully.');
  } catch(e) {
   snack('PDF report could not be generated: $e');
  } finally {
   document.dispose();
  }
 }

  List<List<dynamic>> parsePdf(String text){
  // ICICI statements place the merchant, transaction amount and UPI reference
  // on separate visual lines. Preserve layout spacing and parse each numbered
  // transaction row instead of expecting date/narration/amount on one line.
  final rows=<List<dynamic>>[['Date','Narration','Debit','Credit']];
  final iciciRow=RegExp(r'^\s*(\d{1,5})\s+(\d{1,2}[./-]\d{1,2}[./-]\d{2,4})\s+(.*)$');
  final money=RegExp(r'\d[\d,]*\.\d{2}');
  final skip=<String>[
   'transaction remarks','withdrawal amount','deposit amount','balance (inr)',
   'transaction date','s no.','www.icici.bank.in','dial your bank',
   'please call from your registered mobile number','never share your otp',
   'statement of transactions','your base branch:','ground floor, industry house',
   'camac street','west bengal - india','banjemari koliya','amount (inr)'
  ];
  bool inTable=false;
  final narrationLines=<String>[];
  var recognized=0;
  for(final line in text.split(RegExp(r'[\r\n]+'))){
   if(line.toLowerCase().contains('s no') && (line.toLowerCase().contains('date') || line.toLowerCase().contains('transaction'))){inTable=true;narrationLines.clear();continue;}
   if(!inTable)continue;
   final lower=line.toLowerCase();
   if(skip.any((s)=>lower.contains(s)))continue;
   final match=iciciRow.firstMatch(line);
   if(match!=null){
    final values=money.allMatches(match.group(3)!).toList();
    if(values.length>=2){
     final transactionAmount=values[values.length-2];
     final amount=double.tryParse(transactionAmount.group(0)!.replaceAll(',',''))??0;
     final groupStart=line.indexOf(match.group(3)!);final absolutePosition=(groupStart<0?0:groupStart)+transactionAmount.start;
     // In this ICICI layout, withdrawal amounts start left of the deposit
     // column; deposits are consistently positioned farther to the right.
     final lowerHeader=text.toLowerCase();
     final debitHeader=lowerHeader.indexOf('withdrawal amount');
     final creditHeader=lowerHeader.indexOf('deposit amount');
     final midpoint=(debitHeader>=0 && creditHeader>=0)?(debitHeader+creditHeader)~/2:-1;
     final isDeposit=midpoint>=0
       ? (creditHeader>debitHeader ? absolutePosition>=midpoint : absolutePosition<midpoint)
       : RegExp(r'\b(cr|credit|credited)\b',caseSensitive:false).hasMatch(line);
     final candidates=narrationLines
      .map((s)=>s.trim())
      .where((s)=>s.isNotEmpty && !RegExp(r'^\d+$').hasMatch(s))
      .where((s)=>!skip.any((x)=>s.toLowerCase().contains(x)))
      .toList();
     final merchant=candidates.reversed.firstWhere(
      (s)=>!s.toUpperCase().startsWith('UPI/'),
      orElse:()=>candidates.isEmpty?'':candidates.last,
     );
     if(amount>0 && merchant.isNotEmpty){
      rows.add([match.group(2),merchant,isDeposit?'':amount.toStringAsFixed(2),isDeposit?amount.toStringAsFixed(2):'']);
      recognized++;
     }
    }
    narrationLines.clear();
    continue;
   }
   if(line.trim().isNotEmpty && !RegExp(r'^\d+$').hasMatch(line.trim())){
    narrationLines.add(line);
   }
  }
  if(recognized>=3)return rows;
  // Keep a conservative fallback for other text-based PDFs.
  final fallback=<List<dynamic>>[['Date','Narration','Amount']];
  final date=RegExp(r'^(\d{1,2}[./-]\d{1,2}[./-]\d{2,4}|\d{4}-\d{2}-\d{2})\s+(.+)$');
  final amt=RegExp(r'(-?\d[\d,]*\.\d{2})(?:\s*(CR|DR))?\s*$',caseSensitive:false);
  for(final line in text.split(RegExp(r'[\r\n]+'))){
   final d=date.firstMatch(line.trim());if(d==null)continue;
   final a=amt.firstMatch(d.group(2)!);if(a==null)continue;
   final narr=d.group(2)!.substring(0,a.start).trim();if(narr.isEmpty)continue;
   fallback.add([d.group(1),narr,(a.group(1)??'')+(a.group(2)==null?'':' '+a.group(2)! )]);
  }
  return fallback;
 }
 List<Txn> parseRows(List<List<dynamic>> rows){if(rows.length<2)return[];String norm(dynamic v)=>v.toString().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'),'');final h=rows.first.map(norm).toList();int ix(List<String> names)=>h.indexWhere((x)=>names.any((n)=>x.contains(n)));final di=ix(['date','transactiondate','valuedate']),ni=ix(['narration','description','particulars','details','remarks','merchant','payee']),de=ix(['debit','withdrawal','paidout']),cr=ix(['credit','deposit','paidin']),am=ix(['amount','transactionamount']);if(di<0||ni<0||(de<0&&cr<0&&am<0))throw Exception('Could not identify Date, Narration and amount columns.');String cell(List<dynamic> r,int i)=>i>=0&&i<r.length?r[i].toString().trim():'';double val(String s)=>double.tryParse(s.replaceAll(RegExp(r'[^0-9.]'),''))??0;DateTime? dt(String s){for(final f in ['dd/MM/yyyy','dd-MM-yyyy','dd.MM.yyyy','d/M/yy','yyyy-MM-dd','dd MMM yyyy']){try{return DateFormat(f).parseStrict(s);}catch(_){}}return null;}final out=<Txn>[];for(final r in rows.skip(1)){final title=cell(r,ni);if(title.isEmpty)continue;final debit=val(cell(r,de)),credit=val(cell(r,cr));final raw=cell(r,am);final income=credit>0?true:debit>0?false:(raw.toLowerCase().contains('cr')||raw.startsWith('+'));final amount=credit>0?credit:debit>0?debit:val(raw);if(amount<=0)continue;final parsedDate=dt(cell(r,di));if(parsedDate==null)continue;final normalizedTitle=title.toLowerCase().replaceAll(RegExp(r'\s+'),' ').trim();final fingerprint='${DateFormat('yyyy-MM-dd').format(parsedDate)}|$normalizedTitle|${amount.toStringAsFixed(2)}|$income';final stableId=base64Url.encode(utf8.encode(fingerprint)).replaceAll('=','');out.add(Txn(id:'stmt_${stableId.substring(0,stableId.length>180?180:stableId.length)}',title:title,amount:amount,date:parsedDate,income:income,category:autoCat(title,income),ledger:income?'Income Account':'Personal Expenses',source:'Statement import'));}return out;}
 String autoCatUnused(String n,bool income){if(income)return'Salary / Income';final s=n.toLowerCase();if(RegExp(r'amazon|flipkart|myntra').hasMatch(s))return'Shopping';if(RegExp(r'swiggy|zomato|restaurant|cafe|food').hasMatch(s))return'Food & Dining';if(RegExp(r'uber|ola|irctc|petrol|fuel|flight').hasMatch(s))return'Travel';if(RegExp(r'electricity|broadband|mobile bill|water bill').hasMatch(s))return'Utilities';if(RegExp(r'bank charge|atm fee').hasMatch(s))return'Bank Charges';return'Other';}
 void snack(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
}
