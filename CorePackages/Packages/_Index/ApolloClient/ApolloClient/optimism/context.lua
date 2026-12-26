local Package = script.Parent.Parent
local Context = {}
local anyEntryTypes = require(script.Parent.anyEntryTypes)

local Slot = require(Package.wry.context).Slot
local slot = Slot.new()
Context.parentEntrySlot = slot
local context = require(Package.wry.context)
Context.bindContext = context.bind
Context.noContext = context.noContext
Context.setTimeout = context.setTimeout

return Context