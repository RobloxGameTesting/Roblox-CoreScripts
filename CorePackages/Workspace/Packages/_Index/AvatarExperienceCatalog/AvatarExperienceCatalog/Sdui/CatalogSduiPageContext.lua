local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)

local context = React.createContext(nil)

return context