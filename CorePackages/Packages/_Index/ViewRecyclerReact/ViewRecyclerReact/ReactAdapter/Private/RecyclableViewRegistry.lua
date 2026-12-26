local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewReadiness = require(ViewRecyclerReact.ReactAdapter.RecyclableViewReadiness)
local Signals = require(ViewRecyclerReact.Parent.Signals)

local object = setmetatable({}, { __mode = "k" })

local RecyclableViewRegistry = {}

function RecyclableViewRegistry.register(callback, p)
	object[callback] = p
end

function RecyclableViewRegistry.isRegistered(key): boolean
	return object[key] ~= nil
end

function RecyclableViewRegistry.getMetadata(callback)
	return object[callback]
end

return RecyclableViewRegistry