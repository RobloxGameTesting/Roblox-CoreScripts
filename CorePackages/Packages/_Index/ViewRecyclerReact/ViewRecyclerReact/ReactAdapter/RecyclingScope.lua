local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)

local React = require(ViewRecyclerReact.Parent.React)
local RecyclingRoot = require(ViewRecyclerReact.ReactAdapter.Private.RecyclingRoot)
local RecyclingScopeContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclingScopeContext)

local createElement = React.createElement
local poolObserver, withPoolObserver

if FFlagViewRecyclerReact084 then
	function poolObserver(p)
		local observePool = p.observePool
		local diagnostics = p.diagnostics
		React.useLayoutEffect(function()
			if diagnostics == nil then
				return nil
			end
			return observePool(diagnostics)
		end, { observePool, diagnostics })
		return nil
	end

	function withPoolObserver(observePool, diagnostics, children)
		return createElement(
			React.Fragment,
			nil,
			createElement(poolObserver, {
				observePool = observePool,
				diagnostics = diagnostics,
			}),
			createElement(React.Fragment, nil, children)
		)
	end
else
	withPoolObserver = nil
	if FFlagViewRecyclerReact08 then
		function poolObserver(p)
			local observePool = p.observePool
			local diagnostics = p.diagnostics
			React.useLayoutEffect(function()
				if diagnostics == nil then
					return nil
				end
				return observePool(diagnostics)
			end, { observePool, diagnostics })
			return nil
		end

		function withPoolObserver(observePool, diagnostics, children)
			return createElement(
				React.Fragment,
				nil,
				createElement(poolObserver, {
					observePool = observePool,
					diagnostics = diagnostics,
				}),
				createElement(React.Fragment, nil, children)
			)
		end
	end
end

local function createRecyclingScope(p)
	local createPortal = if p ~= nil then p.createPortal else nil

	local createdRecyclingScope

	if FFlagViewRecyclerReact084 then
		function createdRecyclingScope(props)
			assert(createPortal ~= nil, "RecyclingScope requires a configured portal renderer")
			local _, setState = React.useState(0)
			local ref = React.useRef(0)
			local ref2 = React.useRef(false)
			local ref3 = React.useRef(false)
			local result = React.useState(function()
				return RecyclingRoot.new(function()
					if not ref2.current then
						setState(function(x)
							return x + 1
						end)
					end
				end, props.maxPoolSize)
			end)

			local function destroyRootIfReady()
				if ref2.current and ref.current == 0 and not ref3.current then
					ref3.current = true
					result.destroy()
				end
			end

			local value = React.useState(function()
				return table.freeze({
					getScope = result.getScope,
					observePool = result.observePool,
					registerConsumer = function()
						assert(not ref3.current, "RecyclingScope: cannot register after destruction")
						ref2.current = false
						ref.current += 1
						local flag = true
						return function()
							if not flag then
								return
							end
							flag = false
							ref.current -= 1
							task.defer(destroyRootIfReady)
						end
					end,
				})
			end)

			React.useLayoutEffect(function()
				result.setMaxPoolSize(props.maxPoolSize)
			end, { result, props.maxPoolSize })

			React.useEffect(function()
				ref2.current = false
				return function()
					ref2.current = true
					task.defer(destroyRootIfReady)
				end
			end, { result })

			local ref4 = React.useCallback(function(vacantHostParent)
				result.setVacantHostParent(vacantHostParent)
			end, { result })

			local portalChilds = {
				Consumers = withPoolObserver(result.observePool, props.diagnostics, props.children),

				ViewRecyclerVacantHostAnchor = createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Visible = false,
					ref = ref4,
				}),
			}
			for k, portalChild in result.getPortalChildren(createPortal) do
				portalChilds[k] = portalChild
			end
			return createElement(RecyclingScopeContext.Provider, { value = value }, portalChilds)
		end
	else
		createdRecyclingScope = nil
		if FFlagViewRecyclerReact08 then
			function createdRecyclingScope(props)
				assert(createPortal ~= nil, "RecyclingScope requires a configured portal renderer")
				local _, setState = React.useState(0)
				local ref = React.useRef(0)
				local ref2 = React.useRef(false)
				local ref3 = React.useRef(false)
				local result = React.useState(function()
					return RecyclingRoot.new(function()
						if not ref2.current then
							setState(function(x)
								return x + 1
							end)
						end
					end, props.maxPoolSize)
				end)

				local function destroyRootIfReady()
					if ref2.current and ref.current == 0 and not ref3.current then
						ref3.current = true
						result.destroy()
					end
				end

				local value = React.useState(function()
					return table.freeze({
						getScope = result.getScope,
						observePool = result.observePool,
						registerConsumer = function()
							assert(not ref3.current, "RecyclingScope: cannot register after destruction")
							ref2.current = false
							ref.current += 1
							local flag = true
							return function()
								if not flag then
									return
								end
								flag = false
								ref.current -= 1
								task.defer(destroyRootIfReady)
							end
						end,
					})
				end)

				React.useLayoutEffect(function()
					result.setMaxPoolSize(props.maxPoolSize)
				end, { result, props.maxPoolSize })

				React.useEffect(function()
					ref2.current = false
					return function()
						ref2.current = true
						task.defer(destroyRootIfReady)
					end
				end, { result })

				local portalChilds = {
					Consumers = withPoolObserver(result.observePool, props.diagnostics, props.children),
				}
				for k, portalChild in result.getPortalChildren(createPortal) do
					portalChilds[k] = portalChild
				end
				return createElement(RecyclingScopeContext.Provider, { value = value }, portalChilds)
			end
		end
	end

	local function RecyclingScope(props)
		local recyclingScope
		local portalChilds
		if FFlagViewRecyclerReact084 then
			recyclingScope = React.useContext(RecyclingScopeContext)
			if recyclingScope == nil then
				return createElement(createdRecyclingScope, props)
			end
		else
			recyclingScope = nil
			portalChilds = nil
			if FFlagViewRecyclerReact08 then
				recyclingScope = React.useContext(RecyclingScopeContext)
				if recyclingScope == nil then
					return createElement(createdRecyclingScope, props)
				end
			else
				assert(createPortal ~= nil, "RecyclingScope requires a configured portal renderer")
				local _, setState = React.useState(0)
				local setState2 = setState
				local ref = React.useRef(0)
				local ref2 = React.useRef(false)
				local ref3 = React.useRef(false)
				local root = React.useState(function()
					return RecyclingRoot.new(function()
						if not ref2.current then
							setState2(function(x)
								return x + 1
							end)
						end
					end)
				end)

				local function destroyRootIfReady()
					if ref2.current and ref.current == 0 and not ref3.current then
						ref3.current = true
						root.destroy()
					end
				end

				local registerConsumer = React.useState(function()
					return function()
						assert(not ref3.current, "RecyclingScope: cannot register after destruction")
						ref2.current = false
						ref.current += 1
						local flag = true
						return function()
							if not flag then
								return
							end
							flag = false
							ref.current -= 1
							task.defer(destroyRootIfReady)
						end
					end
				end)
				local value = React.useMemo(function()
					return {
						root = root,
						listOptions = {
							maxPoolSize = props.maxPoolSize,
							diagnostics = props.diagnostics,
						},
						registerConsumer = registerConsumer,
					}
				end, { props.maxPoolSize, props.diagnostics, registerConsumer, root })

				React.useEffect(function()
					ref2.current = false
					return function()
						ref2.current = true
						task.defer(destroyRootIfReady)
					end
				end, { root })

				portalChilds = {
					Consumers = createElement(RecyclingScopeContext.Provider, { value = value }, props.children),
				}
				for k, portalChild in root.getPortalChildren(createPortal) do
					portalChilds[k] = portalChild
				end
			end
		end

		return (if FFlagViewRecyclerReact084 then withPoolObserver elseif FFlagViewRecyclerReact08 then withPoolObserver else createElement)(
			if FFlagViewRecyclerReact084 then recyclingScope.observePool elseif FFlagViewRecyclerReact08 then recyclingScope.observePool else React.Fragment,
			if FFlagViewRecyclerReact084 then props.diagnostics elseif FFlagViewRecyclerReact08 then props.diagnostics else nil,
			if FFlagViewRecyclerReact084 then props.children elseif FFlagViewRecyclerReact08 then props.children else portalChilds
		)
	end

	return RecyclingScope
end

return { create = createRecyclingScope }