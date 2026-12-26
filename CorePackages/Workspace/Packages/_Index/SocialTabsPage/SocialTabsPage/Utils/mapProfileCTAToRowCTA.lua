local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local UserList = require(parent.UserList)
local ButtonTypes = UserList.Enums.ButtonTypes

local Types = require(SocialTabsPage.Common.Types)

local FFlagUserListActionsV2 = require(parent.SharedFlags).FFlagUserListActionsV2

local function fn() end

local types = {
	JoinExperience = ButtonTypes.Join,
	Chat = ButtonTypes.Chat,
	AddFriend = ButtonTypes.Add,
	AcceptFriendRequest = ButtonTypes.Accept,
	PendingFriendRequest = ButtonTypes.Pending,
}

local function mapProfileCTAToRowCTA(p, byType, p2: string)
	if not p or not p.buttons then
		return nil
	end

	for _, button in p.buttons do
		local kind = types[button.type]
		if kind then
			local fn2 = byType[kind]
			local isDisabled = if kind == ButtonTypes.Pending then true else nil
			if FFlagUserListActionsV2 and button.disabledReason ~= nil then
				isDisabled = true
			end
			return {
				type = kind,
				onActivated = if fn2
					then function()
						fn2(p2)
					end
					else fn,

				isDisabled = isDisabled,
				disabledReason = button.disabledReason,
			}
		end
	end

	return nil
end

return mapProfileCTAToRowCTA