local Package = script.Parent.Parent
local Overlay = require(Package.Enums.Overlay)
local AttributionTraversal = require(Package.Components.AttributionTraversal)

return { [Overlay.AttributionTraversal] = AttributionTraversal }