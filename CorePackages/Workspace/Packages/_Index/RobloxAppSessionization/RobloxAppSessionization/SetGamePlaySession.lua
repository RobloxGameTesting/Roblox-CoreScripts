local SessionType = require(script.Parent.SessionType)

return function(object, p, flag)
	assert(object, "sessionManager can't be nil")

	object:RemoveSessionsWithMetadataKey(SessionType.Metadata.GamePlay.GamePlaySession)
	object:SetSession(SessionType.StructuralIdentifier.Level1, p, p)
	object:SetMetadata(p, SessionType.Metadata.GamePlay.GamePlaySession, "True")
	if flag then
		object:SetMetadata(p, SessionType.Metadata.GamePlay.DeleteOnGameLeave, "True")
	end
end