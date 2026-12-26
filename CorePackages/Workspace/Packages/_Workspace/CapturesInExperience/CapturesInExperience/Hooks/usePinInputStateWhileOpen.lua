local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Default = Enum.MouseBehavior.Default

return function(flag: boolean?, p)
	React.useEffect(function()
		if not flag then
			return
		end

		local instance = if p ~= nil then p else UserInputService

		local v = {
			MouseBehavior = instance.MouseBehavior,
			MouseIconEnabled = instance.MouseIconEnabled,
			MouseIcon = instance.MouseIcon,
		}

		local function pin(propertyName: string, p) -- 4 equivalent calls inferred from this helper
			instance[propertyName] = p
		end

		pin("MouseBehavior", Default) -- inferred equivalent call
		pin("MouseIconEnabled", true) -- inferred equivalent call
		pin("MouseIcon", "") -- inferred equivalent call

		local function watch(propertyName: string, p) -- 2 equivalent calls inferred from this helper
			return instance:GetPropertyChangedSignal(propertyName):Connect(function()
				local entry = instance[propertyName]
				if entry ~= p then
					v[propertyName] = entry
					pin(propertyName, p) -- inferred equivalent call
				end
			end)
		end

		local connections = {
			watch("MouseBehavior", Default), -- inferred equivalent call
			watch("MouseIconEnabled", true), -- inferred equivalent call
			watch("MouseIcon", ""),
		}

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
			instance.MouseBehavior = v.MouseBehavior
			instance.MouseIconEnabled = v.MouseIconEnabled
			instance.MouseIcon = v.MouseIcon
		end
	end, { flag, p })
end