local Players = game:GetService("Players")

local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Foundation = require(parent.Foundation)
local ProfileCard = require(parent.ProfileCard)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local View = Foundation.View

local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagFlyoutSidePanelUseProfileFrameThumbnail = SharedFlags.FFlagFlyoutSidePanelUseProfileFrameThumbnail

local UnibarList = require(InExperienceSideSheet.Components.UnibarList)

local readHasRobloxSubscriptionLua = FFlagEnableBlackbirdCheck and game:GetEngineFeature("ReadHasRobloxSubscriptionLua")

local propertyNames = if readHasRobloxSubscriptionLua
	then { "Name", "DisplayName", "MembershipType", "HasRobloxSubscription" }
	else { "Name", "DisplayName", "MembershipType" }

local function createLocalUserModel(player) -- 3 equivalent calls inferred from this helper
	if player then
		return {
			id = tostring(player.UserId),
			name = player.Name,
			displayName = player.DisplayName,
			membership = player.MembershipType,
		}
	end
	return nil
end

local function isRobloxSubscriber(localPlayer) -- 3 equivalent calls inferred from this helper
	return readHasRobloxSubscriptionLua and localPlayer ~= nil and localPlayer.HasRobloxSubscription == true
end

local function isSameLocalUserModel(p, localUserModel): boolean -- 1 equivalent call inferred from this helper
	if p == nil or localUserModel == nil then
		return p == localUserModel
	end

	return p.id == localUserModel.id
		and p.name == localUserModel.name
		and p.displayName == localUserModel.displayName
		and p.membership == localUserModel.membership
end

local function useLocalUser()
	local state, setState = React.useState(function()
		return createLocalUserModel(Players.LocalPlayer) -- inferred equivalent call
	end)
	local state2, setState2 = React.useState(function()
		return isRobloxSubscriber(Players.LocalPlayer) -- inferred equivalent call
	end)

	React.useEffect(function()
		local connections = {}

		local function listenToPlayer(localPlayer)
			for _, connection in connections do
				connection:Disconnect()
			end
			table.clear(connections)

			setState(createLocalUserModel(localPlayer)) -- inferred equivalent call
			setState2(isRobloxSubscriber(localPlayer)) -- inferred equivalent call

			if localPlayer then
				for _, propertyName in propertyNames do
					table.insert(
						connections,
						localPlayer:GetPropertyChangedSignal(propertyName):Connect(function()
							setState(function(p)
								local localUserModel = createLocalUserModel(localPlayer) -- inferred equivalent call

								if isSameLocalUserModel(p, localUserModel) then -- inferred equivalent call
									return p
								end
								return localUserModel
							end)
							setState2(isRobloxSubscriber(localPlayer)) -- inferred equivalent call
						end)
					)
				end
			end
		end

		local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
			listenToPlayer(Players.LocalPlayer)
		end)
		listenToPlayer(Players.LocalPlayer)

		return function()
			localPlayerChangedConnection:Disconnect()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, {})

	return state, state2
end

local function UserProfileRow(props)
	local localUserModel, state = useLocalUser()

	return React.createElement(View, {
		tag = "row align-y-center gap-small size-full-0 auto-y padding-top-small",

		LayoutOrder = props.layoutOrder,
		testId = "user-profile-row",
	}, {
		ProfileCardContainer = React.createElement(
			View,
			{ tag = "fill auto-y", LayoutOrder = 0 },
			{
				ProfileCard = React.createElement(ProfileCard.ProfileCard, {
					layoutOrder = 0,
					localUserModel = localUserModel,
					isRobloxSubscriber = if FFlagEnableBlackbirdCheck then state else nil,
					isCompact = true,
					useProfileFrameThumbnail = FFlagFlyoutSidePanelUseProfileFrameThumbnail,
				}),
			}
		),
		UnibarList = React.createElement(UnibarList, { layoutOrder = 1 }),
	})
end

return React.memo(UserProfileRow)