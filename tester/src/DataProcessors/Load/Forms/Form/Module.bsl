&atclient
var TableRow export;

// *****************************************
// *********** Form events

&atserver
procedure OnCreateAtServer ( Cancel, StandardProcessing )
	
	loadRepositories ();
	
endprocedure

&atserver
procedure loadRepositories ()
	
	s = "select allowed Repositories.Application as Application, Repositories.Folder as Folder,
	|	case when Settings.Application is null then false else true end as Use
	|from ExchangePlan.Repositories as Repositories
	|	//
	|	// Settings
	|	//
	|	left join InformationRegister.Applications as Settings
	|	on Settings.User = &User
	|	and Settings.Application = Repositories.Application
	|where Repositories.Session = &Session
	|and not Repositories.DeletionMark
	|order by Application";
	q = new Query ( s );
	q.SetParameter ( "User", SessionParameters.User );
	q.SetParameter ( "Session", SessionParameters.Session );
	Object.Repositories.Load ( q.Execute ().Unload () );
	
endprocedure 

&atclient
async function Proceed () export

	if ( MCPRequestProcessing = true and not CheckFilling () ) then
		raise Output.LoadingFilesCheckFillingError ();
	endif;
	changes = await findChanges ();
	params = new Structure ( "Changes, Silent", changes, true );
	changesForm = GetForm ( "DataProcessor.Load.Form.Changes", params, ThisObject );
	await changesForm.Proceed ();

endfunction

&atclient
procedure OnOpen ( Cancel )

	RepositoryForm.SetFocus ( ThisObject );
	LocalFiles.Prepare ();

endprocedure

&atserver
procedure FillCheckProcessingAtServer ( Cancel, CheckedAttributes )
	
	if ( not RepositoryForm.CheckSelection ( Object ) ) then
		Cancel = true;
	endif; 
	if ( not RepositoryForm.CheckFolders ( Object ) ) then
		Cancel = true;
	endif; 
	
endprocedure

// *****************************************
// *********** Group Form

&atclient
async procedure Load ( Command )

	if ( CheckFilling () ) then
		changes = await findChanges ();
		OpenForm ( "DataProcessor.Load.Form.Changes",
			new Structure ( "Changes, Silent", changes, Parameters.Silent ), ThisObject, , , ,
			new NotifyDescription ( "AfterApplyingChanges", ThisObject ) );
	endif;

endprocedure

&atclient
procedure AfterApplyingChanges ( Result, Params ) export
	
	if ( Result <> undefined
		and Result ) then
		Close ();
	endif; 
	
endprocedure 

&atclient
async function findChanges ()

	repositories = new Array ();
	for each repo in Object.Repositories do
		if ( not repo.Use ) then
			continue;
		endif;
		changes = new Array ();
		pathBegins = StrLen ( repo.Folder ) + 2;
		files = await FindFilesAsync ( repo.Folder, "*.*", true );
		for each file in files do
			if ( not validFile ( file.Extension ) ) then
				continue;
			endif;
			p = new Structure ();
			p.Insert ( "Path", RepositoryFiles.FileToPath ( file.FullName, pathBegins ) );
			p.Insert ( "File", FileSystem.GetBaseName ( file.FullName ) );
			p.Insert ( "Extension", file.Extension );
			utc = await file.GetModificationUniversalTimeAsync ();
			p.Insert ( "UTC", utc );
			changes.Add ( p );
		enddo;
		repositories.Add ( new Structure ( "Application, Changes", repo.Application, changes ) );
	enddo;
	return repositories;

endfunction

&atclient
function validFile ( Extension )

	return Extension = RepositoryFiles.BSLFile ()
		or Extension = RepositoryFiles.MXLFile ()
		or Extension = RepositoryFiles.JSONFile ();

endfunction

// *****************************************
// *********** Table Repositories

&atclient
procedure MarkAll ( Command )
	
	checkbox ( true );
	
endprocedure

&atclient
procedure checkbox ( Value )
	
	for each row in Object.Repositories do
		row.Use = Value;
	enddo; 
	
endprocedure 

&atclient
procedure UnmarkAll ( Command )
	
	checkbox ( false );
	
endprocedure

&atclient
procedure RepositoriesOnActivateRow ( Item )
	
	TableRow = Item.CurrentData;
	
endprocedure

&atclient
procedure ReporitoriesFolderStartChoice ( Item, ChoiceData, StandardProcessing )
	
	StandardProcessing = false;
	RepositoryForm.ChooseFolder ( ThisObject );
	
endprocedure

&atclient
procedure ReporitoriesFolderOnChange ( Item )
	
	RepositoryForm.ApplyFolder ( ThisObject );
	
endprocedure

&atclient
procedure RepositoriesBeforeAddRow ( Item, Cancel, Clone, Parent, Folder, Parameter )
	
	Cancel = true;
	
endprocedure

&atclient
procedure RepositoriesBeforeDeleteRow ( Item, Cancel )
	
	Cancel = true;
	
endprocedure
