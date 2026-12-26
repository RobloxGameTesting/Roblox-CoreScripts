local function isPresenceInGame(p): boolean
	if not p then
		return false
	end

	return p.userPresenceType == "InGame" and p.universeId ~= nil and p.universeId ~= ""
end

return isPresenceInGame