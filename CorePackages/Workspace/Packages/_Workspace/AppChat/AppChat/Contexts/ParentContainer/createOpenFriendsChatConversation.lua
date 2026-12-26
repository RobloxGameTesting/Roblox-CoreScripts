local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Promise = require(parent.Promise)
local ChatSessionRefCount = require(AppChat.Hooks.ChatSessionRefCount)

local function createOpenFriendsChatConversation(data)
	local currentPromise

	local count = 0

	return function(p: string)
		ChatSessionRefCount.reserve()
		if currentPromise ~= nil then
			currentPromise:cancel()
		end

		count += 1
		local thisCount = count

		local flag = true
		local function cancelReservation() -- 2 equivalent calls inferred from this helper
			if not flag then
				return
			end

			flag = false

			ChatSessionRefCount.acquire()
			ChatSessionRefCount.release()
		end

		local promise = Promise.resolve()
			:andThen(function()
				if not data.isChatAvailable() then
					return false
				end
				return data.openConversation(p)
			end)
			:andThen(function(flag)
				if not flag then
					return false
				end
				return data.requestSelectFriendsTab()
			end)
			:andThen(function(flag2): boolean
				if not flag2 then
					return false
				end
				data.ensureOpenChat(function()
					return thisCount == count
				end)
				flag = false
				return true
			end)
			:catch(function()
				return false
			end)
			:andThen(function(p)
				if not p then
					cancelReservation() -- inferred equivalent call
				end
				return p
			end)

		local promise2 = Promise.new(function(resolve, reject, onCancel)
			onCancel(function()
				cancelReservation() -- inferred equivalent call
				promise:cancel()
			end)
			promise:andThen(resolve, reject)
		end)
		promise:finally(function()
			if promise:getStatus() == Promise.Status.Cancelled then
				promise2:cancel()
			end
		end)

		currentPromise = promise2
		return promise2
	end
end

return createOpenFriendsChatConversation