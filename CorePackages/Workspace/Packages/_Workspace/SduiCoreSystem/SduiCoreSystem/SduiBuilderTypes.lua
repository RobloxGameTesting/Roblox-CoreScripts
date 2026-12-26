local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local React = require(parent.React)
local UnifiedLogging = require(parent.UnifiedLogging)
local Foundation = require(parent.Foundation)
local CollectionViews = require(parent.CollectionViews)
local Signals = require(parent.Signals)

local SduiActionType = require(SduiCoreSystem.SduiActionType)
local SduiComponentType = require(SduiCoreSystem.SduiComponentType)
local SduiErrors = require(SduiCoreSystem.SduiErrors)
local SduiConfigTypes = require(SduiCoreSystem.SduiConfigTypes)
local SduiDataStoreTypes = require(SduiCoreSystem.SduiDataStoreTypes)
local DataHydration = require(parent.DataHydration)

return {
	SduiBuilderProcessingPhase = { Eager = "Eager", Render = "Render", Lazy = "Lazy" },
}