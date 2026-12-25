#Region Public

// Mutates only the supplied session map. Keep a separate map per scanning session.
//
// Parameters:
//  SessionIndex - Map - mutable index of previously accepted units.
//  UnitKey - String - normalized unit identifier.
//  ContainerID - String - receiving box identifier.
//
// Returns:
//  Structure - decision, original container and attempt count.
Function RegisterScan(SessionIndex, UnitKey, ContainerID) Export

	If IsBlankString(UnitKey) Or IsBlankString(ContainerID) Then
		Return New Structure("Accepted,Decision,Owner,Attempts", False, "invalid", "", 0);
	EndIf;

	Entry = SessionIndex.Get(UnitKey);
	If Entry = Undefined Then
		Entry = New Structure("Owner,Attempts", ContainerID, 1);
		SessionIndex.Insert(UnitKey, Entry);
		Return New Structure("Accepted,Decision,Owner,Attempts", True, "accepted", ContainerID, 1);
	EndIf;

	Entry.Attempts = Entry.Attempts + 1;
	Decision = ?(Entry.Owner = ContainerID, "repeat", "conflict");
	Return New Structure("Accepted,Decision,Owner,Attempts", False, Decision, Entry.Owner, Entry.Attempts);

EndFunction

// Returns the number of successful checks. Raises on the first failure.
//
// Returns:
//  Number - count of passed checks.
Function RunTests() Export

	SessionIndex = New Map;
	FirstScan = RegisterScan(SessionIndex, "A1", "BOX-1");
	CheckResult(FirstScan.Accepted And FirstScan.Attempts = 1, "First scan rejected");
	SecondScan = RegisterScan(SessionIndex, "A1", "BOX-1");
	CheckResult(Not SecondScan.Accepted And SecondScan.Decision = "repeat", "Repeat accepted");
	ThirdScan = RegisterScan(SessionIndex, "A1", "BOX-2");
	CheckResult(Not ThirdScan.Accepted And ThirdScan.Decision = "conflict", "Conflict accepted");
	CheckResult(ThirdScan.Owner = "BOX-1" And ThirdScan.Attempts = 3, "Lost original owner or attempt");
	CheckResult(FirstScan.Attempts = 1, "Previous response modified");
	BadScan = RegisterScan(SessionIndex, "", "BOX-1");
	CheckResult(BadScan.Decision = "invalid" And SessionIndex.Count() = 1, "Blank scan inserted");
	CheckResult(RegisterScan(New Map, "A1", "BOX-2").Accepted, "Session leak");
	Return 7;

EndFunction

#EndRegion

#Region Private

Procedure CheckResult(Condition, FailureMessage)

	If Not Condition Then
		Raise FailureMessage;
	EndIf;

EndProcedure

#EndRegion
