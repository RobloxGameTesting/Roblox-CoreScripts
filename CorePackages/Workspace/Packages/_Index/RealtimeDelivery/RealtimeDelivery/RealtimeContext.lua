local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local parent = RealtimeDelivery.Parent
local React = require(parent.React)

local NotificationService = game:GetService("NotificationService")
local RobloxEventReceiver = require(script.Parent.RobloxEventReceiver)

local robloxEventReceiver = RobloxEventReceiver.new(NotificationService)

return React.createContext(robloxEventReceiver)