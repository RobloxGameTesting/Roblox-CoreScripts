local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local userModel = require(parent.UserLib).Models.UserModel
local addUsers = require(parent.UserLib).Actions.AddUsers

local function extractConversationsAndUsers(items, users)
	local result = {}
	local result2 = {}

	for _, item in items do
		table.insert(result, item.id)
		if item.participant_user_ids then
			for _, participant_user_id in item.participant_user_ids do
				participant_user_id = tostring(participant_user_id)
				if result2[participant_user_id] then
					continue
				end

				local user_data = item.user_data
				if user_data then
					local entry = user_data[participant_user_id]
					if entry then
						local user = users[participant_user_id]
						local result3 = userModel.fromDataTable({
							id = entry.id,
							name = entry.name,
							displayName = if user then user.displayName else entry.display_name,
							isFriend = if user then user.isFriend else false,
						})

						result2[result3.id] = result3
					end
				end
			end
		else
			for _, participant in ipairs(item.participants) do
				if result2[tostring(participant.targetId)] then
					continue
				end

				local user = users[tostring(participant.targetId)] or userModel.fromDataTable({
					id = participant.targetId,
					name = participant.name,
					displayName = participant.displayName,
					isFriend = false,
				})

				result2[user.id] = user
			end
		end
	end

	return result, result2
end

return function(items)
	return function(object)
		if not items then
			return
		end
		local state = object:getState()
		local _, result = extractConversationsAndUsers(items, state.Users or {})

		object:dispatch(addUsers(result))
	end
end