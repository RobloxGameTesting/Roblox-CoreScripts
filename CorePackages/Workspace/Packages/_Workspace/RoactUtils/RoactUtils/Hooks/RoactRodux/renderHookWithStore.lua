local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local RoactRodux = require(parent.RoactRodux)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local act = ReactRoblox.act

local function renderHookWithStore(store, callback, options)
	local result = {}

	local function fn(p)
		result.current = callback(p)
		return nil
	end

	local function createRootElement(props)
		local wrapper = React.createElement(fn, props)
		if store ~= nil then
			wrapper = React.createElement(RoactRodux.StoreProvider, { store = store }, {
				Wrapper = wrapper,
			})
		end
		return wrapper
	end

	local frame = Instance.new("Frame")
	local root = ReactRoblox.createRoot(frame)

	act(function()
		root:render(createRootElement(options or {}))
	end)

	local function rerender(props)
		act(function()
			root:render(createRootElement(props))
		end)
	end

	local function cleanup()
		root:unmount()
	end

	return {
		result = result,
		rerender = rerender,
		cleanup = cleanup,
	}
end

return renderHookWithStore