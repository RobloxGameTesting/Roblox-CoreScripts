local parent = script.Parent.Parent
local parent2 = parent.Parent

local RobloxTranslator = require(parent2.RobloxTranslator)

local function getPeopleHeaderLabel()
	return RobloxTranslator:FormatByKey("InGame.PlayerList.Players")
end

return getPeopleHeaderLabel