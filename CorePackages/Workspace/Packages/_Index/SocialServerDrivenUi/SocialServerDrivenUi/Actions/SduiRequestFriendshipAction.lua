local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local friendsStore = require(parent.DataHydration).Friends.FriendsStore
local friendsStoreChallengeNetwork = require(SocialServerDrivenUi.Networking.friendsStoreChallengeNetwork)
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local Enums = require(parent.FriendsNetworking).Enums

local firePlayerFriendAddTelemetry = require(SocialServerDrivenUi.Analytics.firePlayerFriendAddTelemetry)

local FFlagSduiSearchPeoplePlayerTileTelemetry = require(parent.SharedFlags).FFlagSduiSearchPeoplePlayerTileTelemetry

local rawValue = Enums.FriendshipOriginSourceType.PlayerSearch.rawValue()

local function SduiRequestFriendshipAction(p, p2, p3)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RequestFriendship,
			message = "Missing actionParams",
		}, p3.appPage)
		return
	end

	local targetUserId = actionParams.targetUserId
	if targetUserId == nil or targetUserId == "" then
		p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.RequestFriendship,
			message = "Missing actionParam: targetUserId",
			propName = "targetUserId",
		}, p3.appPage)
		return
	end

	local source = actionParams.source
	local v = if typeof(source) == "string" and source ~= "" then source else rawValue

	friendsStore.get().RequestFriendship(targetUserId, v, nil, friendsStoreChallengeNetwork)
		:andThen(function()
			p3.dependencies.dispatch(setCurrentToastMessage({
				toastMessage = "Feature.Friends.Action.FriendRequestSent",
				isLocalized = false,
			}))
		end)
		:catch(function()
			p3.dependencies.dispatch(setCurrentToastMessage({
				toastMessage = "Feature.Toast.NetworkingError.SomethingIsWrong",
				isLocalized = false,
			}))
		end)

	if FFlagSduiSearchPeoplePlayerTileTelemetry then
		firePlayerFriendAddTelemetry(targetUserId, p2, p3)
	end
end

return SduiRequestFriendshipAction