local Package = script.Parent.Parent
local OpenPublishMakeupLookPrompt = require(Package.Actions.OpenPublishMakeupLookPrompt)
local PromptType = require(Package.PromptType)

return function(p: string, p2, p3)
	return function(object)
		object:dispatch(OpenPublishMakeupLookPrompt(PromptType.PublishMakeupLook, p, p2, p3))
	end
end