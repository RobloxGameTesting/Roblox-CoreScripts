local Package = script.Parent.Parent
local OpenPrompt = require(Package.Actions.OpenPrompt)

local PromptType = require(Package.PromptType)

return function(humanoidDescription, rigType)
	return function(object)
		object:dispatch(OpenPrompt(PromptType.SaveAvatar, {
			humanoidDescription = humanoidDescription,
			rigType = rigType,
		}))
	end
end