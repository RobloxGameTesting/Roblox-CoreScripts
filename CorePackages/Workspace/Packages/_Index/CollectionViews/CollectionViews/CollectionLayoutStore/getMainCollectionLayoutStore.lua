local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local Signals = require(parent.Signals)

local createMainCollectionLayoutStore = require(script.Parent.createMainCollectionLayoutStore)

return Signals.createComputed(createMainCollectionLayoutStore)