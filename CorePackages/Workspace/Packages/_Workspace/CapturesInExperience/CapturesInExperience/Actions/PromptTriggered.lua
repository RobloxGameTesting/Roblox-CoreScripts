local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local PromptType = require(Package.Enums.PromptType)
local Types = require(Package.Types)

return Rodux.makeActionCreator(script.Name, function(promptId, promptType, promptData)
	return {
		promptData = promptData,
		promptId = promptId,
		promptType = promptType,
	}
end)