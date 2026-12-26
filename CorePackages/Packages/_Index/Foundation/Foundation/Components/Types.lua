local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)

local BadgeVariant = require(Foundation.Enums.BadgeVariant)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local StateLayerMode = require(Foundation.Enums.StateLayerMode)

local CursorType = require(Foundation.Enums.CursorType)

local ControlState = require(Foundation.Enums.ControlState)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)

local InputFocusBehavior = require(Foundation.Enums.InputFocusBehavior)

local InputSize = require(Foundation.Enums.InputSize)

local InputPlacement = require(Foundation.Enums.InputPlacement)

local InputVariant = require(Foundation.Enums.InputVariant)

local StatusIndicatorShape = require(Foundation.Enums.StatusIndicatorShape)

local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)

local React = require(parent.React)

return {}