local PeopleService = script:FindFirstAncestor("PeopleService")
local parent = PeopleService.Parent

local Promise = require(parent.Promise)

local function onPersonBlockButtonActivated(player, object, p: number, source: string, _, p2)
	object:trackBlockUserButtonClick(player.UserId, p, source)
	local modalProps = {
		player = player,
		closeModal = function() end,
		analytics = {
			action = function(_, _: string, kind: string, _)
				if kind == "blockUser" then
					object:trackBlockUser(player.UserId, p, source)
				elseif kind == "unblockUser" then
					object:trackUnblockUser(player.UserId, p, source)
				elseif kind == "blockUserButtonClick" then
					object:trackBlockUserButtonClick(player.UserId, p, source)
				end
			end,
		},

		source = source,
		onBlockingSuccess = p2 and p2.onBlockingSuccess or nil,
	}

	local resolvePromise

	local promise = Promise.new(function(resolve)
		resolvePromise = resolve
	end)

	return {
		modalProps = modalProps,
		promise = promise,
		resolvePromise = resolvePromise,
		useToastFlow = true,
	}
end

return onPersonBlockButtonActivated