local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentRegistry = SduiCoreSystem.getSduiComponentRegistry
local SduiComponentType = SduiCoreSystem.SduiComponentType

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiRequestFriendshipAction = SharedFlags.FFlagSduiRequestFriendshipAction
local FFlagLuaAppSduiHomeFriendCarousel = SharedFlags.FFlagLuaAppSduiHomeFriendCarousel
local FFlagLuaAppSduiHomePageSupport = SharedFlags.FFlagLuaAppSduiHomePageSupport
local FFlagSduiUserSearchTile = SharedFlags.FFlagSduiUserSearchTile
local FFlagSduiFriendsOwnedChip = require(SocialServerDrivenUi.Flags.FFlagSduiFriendsOwnedChip)

local function registerSocialComponents()
	local v = {
		[SduiComponentType.FriendCarousel] = if FFlagLuaAppSduiHomeFriendCarousel
			then {
				getLazyComponent = function()
					return require(SocialServerDrivenUi.Components.SduiFriendCarousel)
				end,
			}
			else nil,

		[SduiComponentType.PymkCarousel] = if FFlagLuaAppSduiHomePageSupport
			then {
				getLazyComponent = function()
					return require(SocialServerDrivenUi.Components.SduiPymkCarousel)
				end,
			}
			else nil,

		[SduiComponentType.FriendRequestButton] = if FFlagSduiRequestFriendshipAction
			then {
				getLazyComponent = function()
					return require(SocialServerDrivenUi.Components.SduiFriendRequestButton)
				end,
			}
			else nil,

		[SduiComponentType.UserSearchTile] = if FFlagSduiUserSearchTile
			then {
				getLazyComponent = function()
					return require(SocialServerDrivenUi.Components.SduiUserSearchTile)
				end,
			}
			else nil,

		[SduiComponentType.FriendsOwnedChip] = if FFlagSduiFriendsOwnedChip
			then {
				getLazyComponent = function()
					return require(SocialServerDrivenUi.Components.SduiFriendsOwnedChip)
				end,
			}
			else nil,
	}

	getSduiComponentRegistry().registerComponentDefinitions(v)
end

return registerSocialComponents