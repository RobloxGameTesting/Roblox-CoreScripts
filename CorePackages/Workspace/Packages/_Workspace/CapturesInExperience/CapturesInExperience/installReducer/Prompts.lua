local Package = script.Parent.Parent
local parent = Package.Parent

local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)

local PromptDismissed = require(Package.Actions.PromptDismissed)
local PromptTriggered = require(Package.Actions.PromptTriggered)
local Types = require(Package.Types)

local v = {}

return Rodux.createReducer(v, {
	[PromptDismissed.name] = function(p, p2)
		return Cryo.List.filter(p, function(p)
			return p.PromptId ~= p2.promptId
		end)
	end,

	[PromptTriggered.name] = function(p, data)
		local v = {
			PromptData = data.promptData,
			PromptType = data.promptType,
			PromptId = data.promptId,
		}

		return Cryo.List.join(p, { v })
	end,
})