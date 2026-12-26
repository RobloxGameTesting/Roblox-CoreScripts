local v = {}
local function setAllCommands(allCommands) -- 1 equivalent call inferred from this helper
	v = allCommands
end

return function(allCommands)
	if allCommands then
		setAllCommands(allCommands) -- inferred equivalent call
	end
	return v
end