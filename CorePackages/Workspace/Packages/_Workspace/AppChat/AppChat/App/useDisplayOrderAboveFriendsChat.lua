local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useIsChatBesideSideSheet = require(AppChat.App.useIsChatBesideSideSheet)

local function useDisplayOrderAboveFriendsChat()
	if not useIsChatBesideSideSheet() then
		return nil
	end
	return require(parent.InExperienceSideSheetStore.Constants).FriendsChatOverlayDisplayOrder
end

return useDisplayOrderAboveFriendsChat