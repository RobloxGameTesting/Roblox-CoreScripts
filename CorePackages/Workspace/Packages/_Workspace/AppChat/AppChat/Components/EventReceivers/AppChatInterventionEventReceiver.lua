local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local AppChatNetworking = require(parent.AppChatNetworking)
local ChatModerationStatusRefreshCoordinator = require(AppChat.Stores.ChatModerationStatusRefreshCoordinator)
local getContainsChatSetting = require(AppChat.Utils.getContainsChatSetting)
local partyChatTimeoutReceivedSignal = require(parent.InterventionShared).Signals.partyChatTimeoutReceivedSignal

local result = require(AppChat.Logger):new(script.Name)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local function AppChatInterventionEventReceiver(_)
	local dispatch = useDispatch()

	local v = if FFlagAppChatReactiveFeatureRestrictions
		then React.useMemo(function()
			return ChatModerationStatusRefreshCoordinator.createOwner()
		end, { dispatch })
		else nil

	RealtimeDelivery.useRealtimeNamespace(
		"UserSettingsChanged",
		function(p)
			if p.SettingsChanged and getContainsChatSetting(p.SettingsChanged) then
				if FFlagAppChatReactiveFeatureRestrictions then
					local result2 = ChatModerationStatusRefreshCoordinator.enqueue(v, function()
						return dispatch(AppChatNetworking.rodux.GetChatModerationStatuses.API())
					end)
					result2.promise:catch(function(err)
						result:warning(
							"NetworkingChat failure in UserSettingsChanged->GetChatModerationStatuses, Status: "
								.. tostring(err)
						)
					end)
				else
					dispatch(AppChatNetworking.rodux.GetChatModerationStatuses.API()):catch(function(err)
						result:warning(
							"NetworkingChat failure in UserSettingsChanged->GetChatModerationStatuses, Status: "
								.. tostring(err)
						)
					end)
				end
			end
		end,
		{
			if FFlagAppChatReactiveFeatureRestrictions then v else dispatch,
			dispatch,
		}
	)

	React.useEffect(
		function()
			local connection = partyChatTimeoutReceivedSignal:connect(function(p)
				if FFlagAppChatReactiveFeatureRestrictions then
					local result2 = ChatModerationStatusRefreshCoordinator.enqueue(v, function()
						return dispatch(
							AppChatNetworking.rodux.GetChatModerationStatuses.API(
								if p then { p } else {}
							)
						)
					end)
					result2.promise:catch(function(err)
						result:warning(
							"NetworkingChat failure in partyChatTimeoutReceivedSignal->GetChatModerationStatuses, Status: "
								.. tostring(err)
						)
					end)
				else
					dispatch(
						AppChatNetworking.rodux.GetChatModerationStatuses.API(
							if p then { p } else {}
						)
					):catch(function(err)
						result:warning(
							"NetworkingChat failure in partyChatTimeoutReceivedSignal->GetChatModerationStatuses, Status: "
								.. tostring(err)
						)
					end)
				end
			end)

			return function()
				if connection then
					connection:disconnect()
				end
				if FFlagAppChatReactiveFeatureRestrictions then
					ChatModerationStatusRefreshCoordinator.cancelOwner(v)
				end
			end
		end,
		{
			if FFlagAppChatReactiveFeatureRestrictions then v else dispatch,
			dispatch,
		}
	)

	return nil
end

return AppChatInterventionEventReceiver