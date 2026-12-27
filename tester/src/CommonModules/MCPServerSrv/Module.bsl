function Settings ( val MCP ) export

	address = ? ( MCP = undefined, Constants.MCPServer.Get (), MCP );
	parts = StrSplit ( address, ":" );
	if ( parts.Count () = 2 ) then
		return new Structure ( "Address, Port, EditScenarios",
			parts [ 0 ], parts [ 1 ], Logins.CanEditScenarios () );
	endif;

endfunction
