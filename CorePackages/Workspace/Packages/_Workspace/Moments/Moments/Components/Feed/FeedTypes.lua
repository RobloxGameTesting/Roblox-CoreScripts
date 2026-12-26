local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsTypes = require(parent.MomentsTypes)

local VerticalPager = require(Moments.Components.VerticalPager)
local RecommendationContentType = require(Moments.Analytics.RecommendationContentType)
local SignalActionType = require(Moments.Enums.SignalActionType)
local SignalPreferenceType = require(Moments.Enums.SignalPreferenceType)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)

return {}