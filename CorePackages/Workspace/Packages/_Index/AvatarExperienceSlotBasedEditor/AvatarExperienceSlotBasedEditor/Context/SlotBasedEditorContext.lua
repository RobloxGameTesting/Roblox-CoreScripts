local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local Categories = require(script.Parent.Parent.Enums.Categories)
local ScreenLayout = require(script.Parent.Parent.Enums.ScreenLayout)
local ItemView = require(script.Parent.Parent.Enums.ItemView)
local createCategoryInventoryStore = require(script.Parent.Parent.Stores.createCategoryInventoryStore)
local createSortAndFiltersStore = require(script.Parent.Parent.Stores.createSortAndFiltersStore)
local createSlotBasedEditorStore = require(script.Parent.Parent.Stores.createSlotBasedEditorStore)
local createThumbnailLatencyStore = require(script.Parent.Parent.Stores.createThumbnailLatencyStore)

local React = require(parent.React)
local Types = require(script.Parent.Parent.Types)

local context = React.createContext(nil)
return context