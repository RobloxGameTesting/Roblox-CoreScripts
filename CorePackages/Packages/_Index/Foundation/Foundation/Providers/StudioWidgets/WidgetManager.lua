local HttpService = game:GetService("HttpService")

local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local filter = Dash.filter
local values = Dash.values

local Flags = require(Foundation.Utility.Flags)
local StudioUri = require(Foundation.Utility.Plugin.StudioUri)

local Logger = require(Foundation.Utility.Logger)

local WidgetManager = {}
WidgetManager.__index = WidgetManager

function WidgetManager.new(widgetsApi)
	local self = setmetatable({}, WidgetManager)

	self._widgetsApi = widgetsApi
	self._pendingRegisters = {}
	self._pendingDeregisters = {}
	self._registeredWidgets = {}
	self._signals = {}
	self._deferredAncestrySignals = {}
	self._running = false

	return self
end

local function getWidgetHost(widget): Instance? -- 2 equivalent calls inferred from this helper
	local pluginGui = widget:FindFirstAncestorWhichIsA("PluginGui")
	if pluginGui then
		return pluginGui
	end
	return widget:FindFirstAncestorWhichIsA("ScreenGui")
end

local function makeRegistration(uri, widget, widgetHost) -- 1 equivalent call inferred from this helper
	return {
		Uri = uri,
		Widget = widget,
		DEPRECATED_PluginGui = widgetHost,
		Position = widget.AbsolutePosition,
		Size = widget.AbsoluteSize,
		Visible = widget:GetStyled("Visible"),
	}
end

function WidgetManager:nextId(): string
	return HttpService:GenerateGUID(false)
end

function WidgetManager:flush()
	if Flags.FoundationWidgetManagerSnapshotFlush then
		local pendingDeregisters = self._pendingDeregisters
		local pendingRegisters = self._pendingRegisters
		self._pendingDeregisters = {}
		self._pendingRegisters = {}

		self:_flushWith(pendingDeregisters, pendingRegisters)
	else
		self:_flushWith(self._pendingDeregisters, self._pendingRegisters)
		self._pendingDeregisters = {}
		self._pendingRegisters = {}
	end
end

function WidgetManager:_flushWith(pendingDeregisters, pendingRegisters)
	local pendingDeregisters2 = {}
	for k, pendingDeregister in pendingDeregisters do
		table.insert(pendingDeregisters2, pendingDeregister)
		self._registeredWidgets[k] = nil
	end
	if #pendingDeregisters2 > 0 then
		pcall(function()
			self._widgetsApi:DeregisterAsync(pendingDeregisters2)
		end)
	end

	local list = if Flags.FoundationWidgetManagerSnapshotFlush then {} else nil
	local filtered = filter(values(pendingRegisters), function(p): boolean
		local hasLayerCollector = p.Widget:FindFirstAncestorWhichIsA("LayerCollector") ~= nil
		if Flags.FoundationWidgetManagerSnapshotFlush and not hasLayerCollector then
			table.insert(list, p)
		end
		return hasLayerCollector
	end)

	if Flags.FoundationWidgetManagerSnapshotFlush then
		for _, item in list do
			local str = StudioUri.toString(item.Uri)
			if not self._deferredAncestrySignals[str] then
				self._deferredAncestrySignals[str] = item.Widget.AncestryChanged:Connect(function(_, parent)
					if parent == nil then
						local deferredAncestrySignal = self._deferredAncestrySignals[str]
						if deferredAncestrySignal then
							deferredAncestrySignal:Disconnect()
							self._deferredAncestrySignals[str] = nil
						end
						return
					end
					if item.Widget:FindFirstAncestorWhichIsA("LayerCollector") then
						local deferredAncestrySignal = self._deferredAncestrySignals[str]
						if deferredAncestrySignal then
							deferredAncestrySignal:Disconnect()
							self._deferredAncestrySignals[str] = nil
						end
						self:register(item.Uri, item.Widget)
					end
				end)
			end
		end
	end

	local uris = {}
	for _, v in filtered do
		v.Position = v.Widget.AbsolutePosition
		v.Size = v.Widget.AbsoluteSize
		v.Visible = v.Widget:GetStyled("Visible")
		local str = StudioUri.toString(v.Uri)
		local DEPRECATED_PluginGui = v.DEPRECATED_PluginGui

		local signal = self._signals[str]
		if signal then
			if signal.Widget ~= v.Widget then
				signal.PositionChanged:Disconnect()
				signal.SizeChanged:Disconnect()
				signal.VisibleChanged:Disconnect()
				signal.AncestryChanged:Disconnect()
			elseif signal.Host ~= DEPRECATED_PluginGui then
				signal.Host = DEPRECATED_PluginGui
				table.insert(uris, v.Uri)
				continue
			else
				continue
			end
		end

		self._signals[str] = {
			Widget = v.Widget,
			Host = DEPRECATED_PluginGui,
			PositionChanged = v.Widget:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
				self:register(v.Uri, v.Widget)
			end),
			SizeChanged = v.Widget:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				self:register(v.Uri, v.Widget)
			end),
			VisibleChanged = v.Widget:GetStyledPropertyChangedSignal("Visible"):Connect(function()
				self:register(v.Uri, v.Widget)
			end),
			AncestryChanged = v.Widget.AncestryChanged:Connect(function(_, parent)
				if not parent then
					self:deregister(v.Uri)
				end
			end),
		}
	end

	if #uris > 0 then
		pcall(function()
			self._widgetsApi:DeregisterAsync(uris)
		end)
	end

	if #filtered > 0 then
		self._widgetsApi:RegisterAsync(filtered)
	end
end

function WidgetManager:_run()
	if self._running then
		return
	end
	self._running = true
	task.defer(function()
		self._running = false
		self:flush()
	end)
end

function WidgetManager:register(uri, widget)
	local widgetHost = getWidgetHost(widget) -- inferred equivalent call
	if widgetHost then
		local str = StudioUri.toString(uri)
		if Flags.FoundationWidgetManagerSnapshotFlush then
			local deferredAncestrySignal = self._deferredAncestrySignals[str]
			if deferredAncestrySignal then
				deferredAncestrySignal:Disconnect()
				self._deferredAncestrySignals[str] = nil
			end
		end
		self._registeredWidgets[str] = widget
		self._pendingRegisters[str] = { Uri = uri, Widget = widget, DEPRECATED_PluginGui = widgetHost }
		self._pendingDeregisters[str] = nil
		self:_run()
	end
end

function WidgetManager:refreshAsync(uri): boolean
	local str = StudioUri.toString(uri)
	local registeredWidget = self._registeredWidgets[str]
	if not registeredWidget then
		return false
	end
	local widgetHost = getWidgetHost(registeredWidget) -- inferred equivalent call
	if not widgetHost then
		return false
	end

	self._widgetsApi:RegisterAsync({ makeRegistration(uri, registeredWidget, widgetHost) }) -- inferred equivalent call
	return true
end

function WidgetManager:deregister(uri, widget)
	local str = StudioUri.toString(uri)
	self._pendingDeregisters[str] = uri
	if Flags.FoundationWidgetManagerSnapshotFlush then
		self._pendingRegisters[str] = nil
		local deferredAncestrySignal = self._deferredAncestrySignals[str]
		if deferredAncestrySignal then
			deferredAncestrySignal:Disconnect()
			self._deferredAncestrySignals[str] = nil
		end
	end
	local signal = self._signals[str]
	if signal then
		if widget == nil or signal.Widget == widget then
			signal.PositionChanged:Disconnect()
			signal.SizeChanged:Disconnect()
			signal.VisibleChanged:Disconnect()
			signal.AncestryChanged:Disconnect()
			self._signals[str] = nil
		else
			Logger:warning(`WidgetManager:deregister called with mismatched widget for uri {str}`)
		end
	end
	self:_run()
end

function WidgetManager:destroy()
	for _, signal in self._signals do
		signal.PositionChanged:Disconnect()
		signal.SizeChanged:Disconnect()
		signal.VisibleChanged:Disconnect()
		signal.AncestryChanged:Disconnect()
	end
	if Flags.FoundationWidgetManagerSnapshotFlush then
		for _, deferredAncestrySignal in self._deferredAncestrySignals do
			deferredAncestrySignal:Disconnect()
		end
		self._deferredAncestrySignals = {}
	end
	self._signals = {}
	self._pendingRegisters = {}
	self._pendingDeregisters = {}
	self._registeredWidgets = {}
end

return WidgetManager