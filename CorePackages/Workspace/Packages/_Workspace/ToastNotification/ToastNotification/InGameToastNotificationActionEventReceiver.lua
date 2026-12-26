local parent = script.Parent
local parent2 = parent.Parent
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local MessageBusService = game:GetService("MessageBusService")

local React = require(parent2.React)
local LifecycleEvents = require(script.Parent.utils.LifecycleEvents)
local kind = require(parent.type)
local NotificationTypeEnum = kind.NotificationTypeEnum
local GuiObjectUtils = require(parent2.GuiObjectUtils)
local Logger = require(parent.Logger)

local FFlagEnablePresenceOnlineInviteReceiver = require(parent.Flags.FFlagEnablePresenceOnlineInviteReceiver)

local FFlagToastFriendRequestActionWithoutPlayer = require(parent.Flags.FFlagToastFriendRequestActionWithoutPlayer)
local respondToFriendRequest = require(parent.Requests.respondToFriendRequest)
local logFriendRequestToastAction = require(parent.analytics.logFriendRequestToastAction)

local useProperty = GuiObjectUtils.useProperty

local messageId = MessageBusService:GetMessageId("ToastNotifications", "PresenceOnlineToast")

local function InGameToastNotificationActionEventReceiver()
	local property = useProperty(Players, "LocalPlayer")
	local property2 = if FFlagEnablePresenceOnlineInviteReceiver then useProperty(game, "PlaceId") else nil

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.FriendRequestReceived,
			function(data)
				if data and data.userActionType == "click" and data.notificationData and data.visualItem then
					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)
					local senderUserId = decoded.senderUserId
					if senderUserId and property then
						local player = Players:GetPlayerByUserId(tonumber(senderUserId))
						local eventName = data.visualItem.eventName

						if
							FFlagToastFriendRequestActionWithoutPlayer
							and not player
							and (eventName == "AcceptFriend" or eventName == "IgnoreFriend")
						then
							local text = eventName == "AcceptFriend" and "accept" or "decline"

							respondToFriendRequest(senderUserId, text == "accept")
								:andThen(function()
									logFriendRequestToastAction(text, "success")
								end)
								:catch(function(err)
									Logger:warning(`Friend request toast {text} failed: {tostring(err)}`)
									logFriendRequestToastAction(text, "failure")
								end)
						elseif data.visualItem.eventName == "AcceptFriend" then
							property:RequestFriendship(player)
						elseif data.visualItem.eventName == "IgnoreFriend" then
							property:RevokeFriendship(player)
						end
					end
				end
			end
		)
		return function()
			callback()
		end
	end, { property })

	if FFlagEnablePresenceOnlineInviteReceiver then
		local getLocalizedStrings = require(parent2.NotificationsCommon).LocalizationHelper.getLocalizedStrings
		local localizedStrings = getLocalizedStrings({
			inviteSuccess = "Feature.SocialContextToast.Message.InvitationConfirmation",
			inviteFailure = "Feature.SocialContextToast.Message.InvitationFailure",
		})
		local inviteSuccess = localizedStrings.inviteSuccess
		local inviteFailure = localizedStrings.inviteFailure

		React.useEffect(function()
			local flag = true
			local connection = MessageBusService:Subscribe(
				messageId,
				function(p)
					if type(p) ~= "table" then
						return
					end

					local senderUserId = p.senderUserId
					if not senderUserId or not property or not property2 or property2 <= 0 then
						return
					end

					local postSendExperienceInvite = require(parent2.GameInvite).PostSendExperienceInvite
					local guiService = require(parent2.MockableProxyServices).GuiService
					local HttpRequest = require(parent2.HttpRequest)
					local config = HttpRequest.config({
						requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
						maxRetryCount = 0,
					})
					local result = postSendExperienceInvite(
						config,
						tostring(senderUserId),
						tostring(property2),
						"OnlineFriendPresence"
					)

					result:andThen(function()
						Logger:info("PresenceOnlineToast experience invite sent")
						if flag then
							guiService:SendNotification({ Title = inviteSuccess })
						end
					end, function()
						Logger:warning("PresenceOnlineToast experience invite failed")
						if flag then
							guiService:SendNotification({ Title = inviteFailure })
						end
					end)
				end,
				false,
				false
			)

			return function()
				flag = false
				connection:Disconnect()
			end
		end, { property, property2, inviteSuccess, inviteFailure })
	end
end

return InGameToastNotificationActionEventReceiver