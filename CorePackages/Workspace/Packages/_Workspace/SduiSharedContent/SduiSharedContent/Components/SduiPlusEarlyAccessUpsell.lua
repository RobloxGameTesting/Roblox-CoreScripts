local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local React = require(parent.React)
local GamePlayButton = require(parent.GamePlayButton)
local PlusEarlyAccessUpsellBanner = GamePlayButton.PlusEarlyAccessUpsellBanner

local function SduiPlusEarlyAccessUpsell(props)
	if props.universeId == nil then
		return nil
	end

	return React.createElement(PlusEarlyAccessUpsellBanner, {
		universeId = props.universeId,
		LayoutOrder = props.layoutOrder,
	})
end

return React.memo(SduiPlusEarlyAccessUpsell)