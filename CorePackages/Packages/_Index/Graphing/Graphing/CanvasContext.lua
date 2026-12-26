local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local CanvasUtil = require(Graphing.Util.CanvasUtil)

local context = React.createContext(CanvasUtil.createDefaultFunctions())
return context