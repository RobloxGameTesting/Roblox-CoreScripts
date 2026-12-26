local HttpRbxApiService = game:GetService("HttpRbxApiService")
local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")

local Package = script.Parent.Parent

local Network = Package.Network

local AppChatNetworking = require(CorePackages.Workspace.Packages.AppChatNetworking)
local httpRequest = require(Network.httpRequest)
local GetPlaceInfos = require(Network.Requests.GetPlaceInfos)
local constructGameLinkUrl = require(Package.Utility.constructGameLinkUrl)

local result = httpRequest(HttpRbxApiService)

local Constants = require(Package.Resources.Constants)
local InviteStatus = Constants.InviteStatus

local ReceivedUserInviteStatus = require(Package.Actions.ReceivedUserInviteStatus)

return function(p, p2)
	return function(object)
		local state = object:getState()

		if state.invites[tostring(p)] == InviteStatus.Pending then
			return
		end

		object:dispatch(ReceivedUserInviteStatus(p, InviteStatus.Pending))

		if RunService:IsStudio() then
			spawn(function()
				object:dispatch(ReceivedUserInviteStatus(p, InviteStatus.Failed))
			end)
			return
		end

		return GetPlaceInfos(result, { p2 }):andThen(function(p)
			local responseBody = p.responseBody

			local entry = responseBody[1]
			assert(entry, "Error fetching placeInfos")

			entry.placeId = tostring(entry.placeId)
			entry.universeId = tostring(entry.universeId)

			return entry
		end):andThen(function(p3)
			local text = string.format("Come join me in %s", p3.name)
			assert(p3.universeRootPlaceId, "Failed to get universe root place id")
			text ..= "\n" .. constructGameLinkUrl(p3.universeRootPlaceId)
			return AppChatNetworking.http.CreateConversation(nil, "one_to_one", { p }):andThen(function(p)
				local conversation = p.responseBody.conversations[1]
				assert(conversation, "Failed to create conversation")
				return AppChatNetworking.http.SendChatTextMessage(nil, conversation.id, text):andThen(function(p)
					local message = p.responseBody.messages[1]
					assert(message, "Failed to send message")
					local status = message.status

					return {
						resultType = status == "success" and "Success" or "Failed",
						conversationId = conversation.id,
						placeId = p3.universeRootPlaceId,
					}
				end)
			end)
				:catch(function(err)
					warn("Failed to send invite: " .. tostring(err))
				end)
		end):andThen(function(object2)
			local success, result = object2:await()
			assert(success, "Failed to unroll promise after friend invitation: " .. tostring(result))
			object2 = result

			local resultType = object2.resultType
			object:dispatch(ReceivedUserInviteStatus(p, InviteStatus[resultType] or InviteStatus.Failed))
			return object2
		end, function(_)
			object:dispatch(ReceivedUserInviteStatus(p, InviteStatus.Failed))
		end)
	end
end