local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary

local Actions = ExpChat.Actions
local ClientSettingsLoaded = require(Actions.ClientSettingsLoaded)
local ClientSettingsChanged = require(Actions.ClientSettingsChanged)

local v = { preferredTransparency = 1 }

return Rodux.createReducer(v, {
	[ClientSettingsLoaded.name] = function(p, p2)
		return Dictionary.join(p, p2.value)
	end,

	[ClientSettingsChanged.name] = function(p, p2)
		return Dictionary.join(p, { [p2.property] = p2.value })
	end,
})