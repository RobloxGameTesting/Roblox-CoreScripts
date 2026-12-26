local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local createAvatarEditorStores = require(script.Parent.Parent.Stores.createAvatarEditorStores)

local React = require(parent.React)

local context = React.createContext(nil)
return context