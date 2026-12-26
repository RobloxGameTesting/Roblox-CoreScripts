local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local UIBlox = require(parent.UIBlox)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local defineFastInt = game:DefineFastInt("AppChatVerticalConstraintThreshold", 300)

return function(): boolean
	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize

	return absoluteSize.Y <= defineFastInt
end