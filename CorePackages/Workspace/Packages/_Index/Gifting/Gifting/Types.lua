local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local HttpClient = require(parent.HttpClient)

local Constants = require(Gifting.Constants)
local ItemType = require(Gifting.Enums.ItemType)
local GiftEligibility = require(Gifting.Enums.GiftEligibility)
local RequiredAction = require(Gifting.Enums.RequiredAction)
local UserRelationship = require(Gifting.Enums.UserRelationship)
local FailureReason = require(Gifting.Enums.FailureReason)
local AmpRecourseAction = require(Gifting.Enums.AmpRecourseAction)

return {}