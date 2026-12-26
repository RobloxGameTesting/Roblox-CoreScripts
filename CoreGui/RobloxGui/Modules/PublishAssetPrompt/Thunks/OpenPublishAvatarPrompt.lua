local Package = script.Parent.Parent
local OpenPublishAvatarPrompt = require(Package.Actions.OpenPublishAvatarPrompt)
local PromptType = require(Package.PromptType)

return function(p: string, p2)
	return function(object)
		object:dispatch(OpenPublishAvatarPrompt(PromptType.PublishAvatar, p, p2))
	end
end