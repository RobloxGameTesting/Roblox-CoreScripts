local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UserCtaCommon = require(parent.UserCtaCommon)

local viewProfileSourceValues = require(GameJoinCard.Analytics.AnalyticsConstants).viewProfileSourceValues

return {}