local Squads = script:FindFirstAncestor("Squads")
local HttpService = game:GetService("HttpService")

local dependencies = require(Squads.dependencies)

local Cryo = dependencies.Cryo
local NetworkingSquads = dependencies.NetworkingSquads

local function encodeInvitees(invitedUserIds)
	local mapped = Cryo.List.map(invitedUserIds, function(invitedUserId)
		return tonumber(invitedUserId)
	end)

	local success, result = pcall(function()
		return HttpService:JSONEncode(mapped)
	end)

	if success then
		return result
	end

	return "[]"
end

return function(
	squadId: string,
	parentChannelId: string,
	userId: string,
	invitedUserIds,
	callback,
	isReparented: boolean
)
	return function(object)
		return object:dispatch(NetworkingSquads.SquadInvite.API({
			squadId = squadId,
			parentChannelId = parentChannelId,
			invitedUserIds = invitedUserIds,
			isReparented = isReparented,
		}))
			:andThen(function()
				callback({
					isSuccess = true,
					inviteeUserIds = encodeInvitees(invitedUserIds),

					inviteeCount = #invitedUserIds,
					userId = tonumber(userId),
				})
			end)
			:catch(function(err)
				local body = err.Body
				local success, result = pcall(function()
					return HttpService:JSONDecode(body)
				end)

				local errorType = if success then result.errorType else nil

				local inviteeUserIds = encodeInvitees(invitedUserIds)

				callback({
					isSuccess = false,
					errorMessage = errorType,
					errorType = if err.StatusCode then tostring(err.StatusCode) else nil,
					inviteeUserIds = inviteeUserIds,
					inviteeCount = #invitedUserIds,
					userId = tonumber(userId),
				})
			end)
	end
end