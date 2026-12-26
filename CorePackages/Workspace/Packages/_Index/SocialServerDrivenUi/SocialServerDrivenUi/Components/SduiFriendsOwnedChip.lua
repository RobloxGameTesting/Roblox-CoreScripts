local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SocialProof = require(parent.SocialProof)

local FriendsOwnedChip = SocialProof.Chips.FriendsOwnedChip
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local byItemType = {
	Asset = "Asset",
	Bundle = "Bundle",
}

local function readItemId(itemId) -- 1 equivalent call inferred from this helper
	if typeof(itemId) == "number" then
		return tostring(itemId)
	end
	if typeof(itemId) == "string" and itemId ~= "" then
		return itemId
	end
	return nil
end

local function SduiFriendsOwnedChip(props)
	local itemId = readItemId(props.itemId) -- inferred equivalent call
	local itemType = props.itemType
	local itemType2 = if itemType then byItemType[itemType] else nil
	local flag = itemId ~= nil and itemType2 ~= nil

	local sduiContext = props.sduiContext
	React.useEffect(function()
		if flag then
			return
		end
		sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidProps, {
			name = "FriendsOwnedChip",
			message = `Unsupported item: {itemType} {itemId}`,
		}, sduiContext.appPage)
	end, { flag, sduiContext, itemType, itemId })

	if itemId == nil or itemType2 == nil then
		return nil
	end

	return React.createElement(FriendsOwnedChip, {
		itemId = itemId,
		itemType = itemType2,
		fromProfile = false,

		layoutOrder = props.layoutOrder,
	})
end

return React.memo(SduiFriendsOwnedChip)