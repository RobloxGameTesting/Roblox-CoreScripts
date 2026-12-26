local Package = script.Parent.Parent
local OpenPublishAvatarAssetPrompt = require(Package.Actions.OpenPublishAvatarAssetPrompt)
local PromptType = require(Package.PromptType)

return function(p, p2: string, p3)
	return function(object)
		object:dispatch(OpenPublishAvatarAssetPrompt(PromptType.PublishAvatarAsset, p, p2, p3))
	end
end