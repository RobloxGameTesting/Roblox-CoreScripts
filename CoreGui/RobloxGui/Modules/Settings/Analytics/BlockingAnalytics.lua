local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Cryo = require(CorePackages.Packages.Cryo)

local BlockingAnalytics = {}
BlockingAnalytics.__index = BlockingAnalytics

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

function BlockingAnalytics.new(localUserId: number?, p)
	localUserId = localUserId or localPlayer.UserId

	assert(localUserId, "BlockingAnalytics must be passed the ID of the local user")

	local self = {
		_eventStreamImpl = p and p.EventStream or RbxAnalyticsService,
		localUserId = localUserId,
	}
	setmetatable(self, BlockingAnalytics)

	return self
end

function BlockingAnalytics:action(p, p2, options)
	options = Cryo.Dictionary.join(options or {}, { blockerUserId = self.localUserId })

	self._eventStreamImpl:SendEventDeferred("AccountSettingsApi", p, p2, options)
end

return BlockingAnalytics