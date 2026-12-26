local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent

local Signal = require(parent.Signal)
local Logger = require(Achievements.Logger)
local GetUserVoteCount = require(Achievements.Requests.GetUserVoteCount)
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local Dash = require(parent.Dash)

local VoteCountRefresher = {}

function VoteCountRefresher:init(fireVoteCountChanged, store, requestImpl, platformCloudStorageService)
	self.fireVoteCountChanged = fireVoteCountChanged
	self.store = store
	self.requestImpl = requestImpl
	self.platformCloudStorageService = platformCloudStorageService
end

function VoteCountRefresher:start()
	self.storeChangedConnection = self.store.changed:connect(function(a, b)
		local localUserGameVoteCounter = b.LocalUserGameVoteCounter
		local localUserGameVoteCounter2 = a.LocalUserGameVoteCounter
		if
			localUserGameVoteCounter ~= localUserGameVoteCounter2
			and localUserGameVoteCounter2.voteCountSinceAppStart > 0
		then
			local lastUniverseId = localUserGameVoteCounter2.lastUniverseId
			self:_checkPollster(lastUniverseId):catch(function(err)
				Logger:warning(err)
			end)
		end
	end)
end

function VoteCountRefresher:_checkPollster(lastUniverseId)
	if self.platformCloudStorageService and self.platformCloudStorageService:IsUserDataAvailable() then
		return Promise.new(function()
			local data = self.platformCloudStorageService:GetUserDataAsync("UniversesVoted").data or {}
			if #data < 5 and not Dash.includes(data, lastUniverseId) then
				table.insert(data, lastUniverseId)
				self.platformCloudStorageService:SetUserDataAsync("UniversesVoted", { data = data })
			end
			self.fireVoteCountChanged(#data)
		end)
	end
	return GetUserVoteCount(self.requestImpl):andThen(function(p)
		if p.responseBody == nil then
			Logger:warning("Response has no body.")
			return
		end

		local voteCount = p.responseBody.voteCount

		if voteCount == nil then
			Logger:warning("Response has no voteCount field.")
			return
		end

		self.fireVoteCountChanged(voteCount)
	end)
end

function VoteCountRefresher:stop()
	if self.storeChangedConnection then
		self.storeChangedConnection:disconnect()
		self.storeChangedConnection = nil
	end
end

return VoteCountRefresher