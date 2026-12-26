local Package = script.Parent.Parent
local React = require(Package.React)
local LuauPolyfill = require(Package.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local RoactNavigation = require(Package.RoactNavigation)
local StackActions = RoactNavigation.StackActions

local SharedFlags = require(Package.SharedFlags)
local FFlagLuaAppDerivedStackAndSwitchState = SharedFlags.FFlagLuaAppDerivedStackAndSwitchState

local ViewState = require(script.Parent.ViewState)

local types = require(script.Parent.types)

local _ = {
	SetCurrent = "SetCurrent",
	SetOpening = "SetOpening",
	SetOpened = "SetOpened",
	SetClosing = "SetClosing",
	SetClosed = "SetClosed",
}

local function RouteViewStatesReducer(list, data)
	local index = Array.findIndex(list, function(item)
		return item.descriptor.key == data.key
	end)

	if data.type == "SetCurrent" then
		for _, route in data.navigationState.routes do
			list = RouteViewStatesReducer(list, {
				type = "SetOpening",
				key = route.key,
				descriptor = data.descriptors[route.key],
			})
		end

		for _, item in list do
			if data.descriptors[item.descriptor.key] == nil then
				list = RouteViewStatesReducer(list, {
					type = "SetClosing",
					key = item.descriptor.key,
				})
			end
		end
	elseif data.type == "SetOpening" then
		if index == -1 then
			list = table.clone(list)
			table.insert(list, {
				viewState = ViewState.Opening,
				descriptor = data.descriptor,
			})
		elseif list[index].viewState == ViewState.Closing then
			list = table.clone(list)
			list[index] = Object.assign({}, list[index], {
				viewState = ViewState.Opening,
				descriptor = data.descriptor,
			})
		elseif list[index].descriptor ~= data.descriptor then
			list = table.clone(list)
			list[index] = Object.assign({}, list[index], { descriptor = data.descriptor })
		end
	elseif data.type == "SetOpened" then
		if index ~= -1 and list[index].viewState == ViewState.Opening then
			list = table.clone(list)
			list[index] = Object.assign({}, list[index], { viewState = ViewState.Opened })
		end
	elseif data.type == "SetClosing" then
		if index ~= -1 and list[index].viewState ~= ViewState.Closing then
			list = table.clone(list)
			list[index] = Object.assign({}, list[index], { viewState = ViewState.Closing })
		end
	elseif data.type == "SetClosed" and index ~= -1 and list[index].viewState == ViewState.Closing then
		list = table.clone(list)
		table.remove(list, index)
	end

	return list
end

local function useStackScreens(p)
	local navigation = p.navigation
	local state = navigation.state
	local descriptors = p.descriptors

	local v, fn = React.useReducer(RouteViewStatesReducer, {})

	if FFlagLuaAppDerivedStackAndSwitchState then
		React.useMemo(function()
			fn({
				type = "SetCurrent",
				navigationState = state,
				descriptors = descriptors,
			})
		end, { state, descriptors })
	else
		React.useLayoutEffect(function()
			fn({
				type = "SetCurrent",
				navigationState = state,
				descriptors = descriptors,
			})
		end, { state, descriptors })
	end

	local callback = React.useCallback(function(toChildKey: string)
		if navigation.state.isTransitioning then
			navigation.dispatch(StackActions.completeTransition({
				key = navigation.state.key,
				toChildKey = toChildKey,
			}))
		end
	end, { navigation })

	local callback2 = React.useCallback(function(p)
		fn({
			type = "SetOpened",
			key = p.descriptor.key,
		})
		callback(p.descriptor.key)
	end, { callback })

	local callback3 = React.useCallback(function(p)
		fn({
			type = "SetClosed",
			key = p.descriptor.key,
		})
	end, {})

	local result = React.useMemo(function()
		return Array.map(v, function(p)
			return Object.assign({}, p, {
				setOpened = function()
					callback2(p)
				end,
				setClosed = function()
					callback3(p)
				end,
			})
		end)
	end, { v, callback2, callback3 })

	return result
end

return useStackScreens