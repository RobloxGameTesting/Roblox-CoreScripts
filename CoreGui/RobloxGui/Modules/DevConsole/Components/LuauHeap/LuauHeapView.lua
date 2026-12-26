local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local LuauHeapHelpContainer = require(script.Parent.LuauHeapHelp.LuauHeapHelpContainer)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Components = script.Parent.Parent.Parent.Components
local HeaderButton = require(Components.HeaderButton)
local BannerButton = require(Components.BannerButton)
local CellLabel = require(Components.CellLabel)
local BoxButton = require(Components.BoxButton)
local LuauHeapViewEntry = require(script.Parent.LuauHeapViewEntry)
local LuauHeapViewStatEntry = require(script.Parent.LuauHeapViewStatEntry)
local LuauHeapViewRefEntry = require(script.Parent.LuauHeapViewRefEntry)
local LuauHeapTypes = require(script.Parent.LuauHeapTypes)
local FoundationHeapCell = require(script.Parent.FoundationHeapCell)
local FFlagLuauHeapProfilerFoundationUI = require(script.Parent.FFlagLuauHeapProfilerFoundationUI)

local Actions = script.Parent.Parent.Parent.Actions
local SetLuauHeapActiveSnapshot = require(Actions.SetLuauHeapActiveSnapshot)
local SetLuauHeapCompareSnapshot = require(Actions.SetLuauHeapCompareSnapshot)

local Constants = require(script.Parent.Parent.Parent.Constants)

local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor
local HeaderFrameHeight = Constants.GeneralFormatting.HeaderFrameHeight
local EntryFrameHeight = Constants.GeneralFormatting.EntryFrameHeight

local ValueCellWidth = Constants.LuauHeapFormatting.ValueCellWidth
local CellPadding = Constants.LuauHeapFormatting.CellPadding
local ValuePadding = Constants.LuauHeapFormatting.ValuePadding
local SnapshotWidth = Constants.LuauHeapFormatting.SnapshotWidth
local SnapshotHighlightSize = Constants.LuauHeapFormatting.SnapshotHighlightSize
local TabsHeight = Constants.LuauHeapFormatting.TabsHeight
local TabButtonWidth = Constants.LuauHeapFormatting.TabButtonWidth
local TabButtonHeight = Constants.LuauHeapFormatting.TabButtonHeight
local TabButtonPad = Constants.LuauHeapFormatting.TabButtonPad
local TabHighlightHeight = Constants.LuauHeapFormatting.TabHighlightHeight
local TableHintHeight = Constants.LuauHeapFormatting.TableHintHeight

local v = {
	graph = {
		hint = "Graph displays the size of the objects in Luau VM aggregated by the shortest path from the root Engine references to them.\n\t\tMost important root references are ModuleScript tables and functions connected to signals or the task scheduler.",

		headers = { "Name", "Size", "Self" },

		initFragmentSource = function(object)
			return object:renderChildren()
		end,
	},
	tag = {
		hint = "This memory breakdown displays how much memory is used by Luau VM types.",
		headers = { "Name", "Size", "Count" },

		initFragmentSource = function(object)
			return object:renderChildrenStats("TagBreakdown")
		end,
	},
	memcat = {
		hint = [[
Memory separated by the category at the time of allocation.
		Memory category is assigned to the thread performing the allocation, not the script.
		Default value is based on the script name. Custom value can be assigned using 'debug.setmemorycategory' API.]],

		headers = { "Name", "Size", "Count" },

		initFragmentSource = function(object)
			return object:renderChildrenStats("MemcatBreakdown")
		end,
	},
	userdata = {
		hint = "This breakdown shows how much memory inside Luau VM is taken by custom Roblox engine classes.\n\t\tFor DataModel classes like 'Part' this does not include the memory taken inside the engine itself.",

		headers = { "Name", "Size", "Count" },

		initFragmentSource = function(object)
			return object:renderChildrenStats("UserdataBreakdown")
		end,
	},
	[game:GetEngineFeature("UnparentedInstances") and "UniqueRefs" or "refs"] = {
		hint = [[
This view shows engine DataModel instances that are only referenced by Luau VM and are not directly parented to the DataModel.
		For each instance, it will show the set of paths that make it accessible and prevent garbage collection.
		Most often, engine Luau references come from ModuleScript tables, active signal connections and active coroutines in the task scheduler.]],

		headers = { "Name", "Count", "Total Instances" },

		initFragmentSource = function(object)
			return object:renderChildrenRefs()
		end,
	},
}

if game:GetEngineFeature("UnparentedInstances") then
	v.UnparentedRefs = {
		hint = [[
This view shows engine DataModel instances that are not parented to any instance (and are also not unique references).
		For each instance, it will show the set of paths that make it accessible and prevent garbage collection.
		]],

		headers = { "Name", "Count", "Total Instances" },

		initFragmentSource = function(object)
			return object:renderUnparentedRefs()
		end,
	}
end

local LuauHeapView = Roact.PureComponent:extend("LuauHeapView")

local function getEmptyStateText(data, p, activeTab: string, searchTerm: string?): string?
	if not data then
		return "No snapshots yet. Create a snapshot to view heap details."
	end

	local flag = false

	if activeTab == "graph" then
		flag = #data.Graph.Children > 0 or p ~= nil and #p.Graph.Children > 0

		if
			not searchTerm
			or searchTerm == ""
			or string.find(string.lower(data.Graph.Name), string.lower(searchTerm), 1, true)
		then
			flag = true
		end
	elseif activeTab == "tag" then
		flag = #data.TagBreakdown > 0
	elseif activeTab == "memcat" then
		flag = #data.MemcatBreakdown > 0
	elseif activeTab == "userdata" then
		flag = #data.UserdataBreakdown > 0
	elseif data.Refs then
		local v = if activeTab == "UnparentedRefs" then data.Refs.UnparentedReferences else data.Refs.Roots
		flag = v ~= nil and #v > 0
	end

	if flag then
		return nil
	end

	if searchTerm and searchTerm ~= "" then
		return "No search results in this tab. Try another search or clear the search."
	end

	return "No entries in this snapshot for this tab."
end

function LuauHeapView:renderSnapshotList()
	local data = self.props.data

	local children = {}

	for layoutOrder, _ in data do
		children[layoutOrder] = Roact.createElement(BannerButton, {
			size = UDim2.new(1, 0, 0, EntryFrameHeight),
			inset = 0,
			isExpanded = false,
			isExpandable = false,
			layoutOrder = layoutOrder,
			onButtonPress = function()
				self.props.dispatchSetLuauHeapActiveSnapshot(layoutOrder)
			end,
		}, {
			name = Roact.createElement(CellLabel, {
				text = `Snapshot #{layoutOrder}`,
				size = UDim2.new(UDim.new(1, 0), UDim.new(1, 0)),
				pos = UDim2.new(0, CellPadding, 0, 0),
			}),

			HorizontalHighlightTop = if self.props.activeSnapshot == layoutOrder
				then Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, SnapshotHighlightSize),
					BackgroundColor3 = LineColor,
				})
				else nil,

			HorizontalHighlightBottom = if self.props.activeSnapshot == layoutOrder
				then Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, SnapshotHighlightSize),
					Position = UDim2.new(0, 0, 1, -SnapshotHighlightSize),
					BackgroundColor3 = LineColor,
				})
				else nil,

			HorizontalHighlightLeft = if self.props.activeSnapshot == layoutOrder
				then Roact.createElement("Frame", {
					Size = UDim2.new(0, SnapshotHighlightSize, 1, 0),
					BackgroundColor3 = LineColor,
				})
				else nil,

			HorizontalHighlightRight = if self.props.activeSnapshot == layoutOrder
				then Roact.createElement("Frame", {
					Size = UDim2.new(0, SnapshotHighlightSize, 1, 0),
					Position = UDim2.new(1, -SnapshotHighlightSize, 0, 0),
					BackgroundColor3 = LineColor,
				})
				else nil,

			Compare = if self.props.activeSnapshot ~= layoutOrder
				then Roact.createElement(BoxButton, {
					text = "Compare",
					size = UDim2.new(0.3, -6, 1, -6),
					pos = UDim2.new(0.7, 3, 0, 3),
					onClicked = function()
						self.props.dispatchSetLuauHeapCompareSnapshot(layoutOrder)
					end,
				})
				else nil,
		})
	end

	return children
end

function LuauHeapView:renderChildren()
	local entry = self.props.data[self.props.activeSnapshot]
	local entry2 = self.props.data[self.props.compareSnapshot]

	return Roact.createElement(LuauHeapViewEntry, {
		tokens = self.props.tokens,
		layoutOrder = 0,
		depth = 0,
		data = if entry then entry.Graph else nil,
		compare = if entry2 then entry2.Graph else nil,
	})
end

function LuauHeapView:renderChildrenStats(key)
	local entry = self.props.data[self.props.activeSnapshot]
	local entry2 = self.props.data[self.props.compareSnapshot]

	local entry3 = entry[key]
	local list = if entry2 then entry2[key] else nil

	local children = {}

	for k, data in entry3 do
		local compare

		if list then
			for _, item in ipairs(list) do
				if data.Name == item.Name then
					compare = item
					break
				end
			end
		end

		children[k] = Roact.createElement(LuauHeapViewStatEntry, {
			tokens = self.props.tokens,
			layoutOrder = -data.Size,
			depth = 0,
			data = data,
			compare = compare,
		})
	end

	return children
end

function LuauHeapView:renderUnparentedRefs()
	local entry = self.props.data[self.props.activeSnapshot]
	local refs = entry.Refs

	if not refs then
		return {}
	end
	local unparentedReferences = refs.UnparentedReferences
	if not unparentedReferences then
		return {}
	end

	local children = {}

	for k, unparentedReference in unparentedReferences do
		children[k] = Roact.createElement(LuauHeapViewRefEntry, {
			tokens = self.props.tokens,
			layoutOrder = -unparentedReference.Instances,
			depth = 0,
			data = unparentedReference,
		})
	end

	return children
end

function LuauHeapView:renderChildrenRefs()
	local entry = self.props.data[self.props.activeSnapshot]

	local refs = entry.Refs

	if not refs then
		return {}
	end
	assert(refs)

	local roots = refs.Roots

	local children = {}

	for k, root in roots do
		children[k] = Roact.createElement(LuauHeapViewRefEntry, {
			tokens = self.props.tokens,
			layoutOrder = -root.Instances,
			depth = 0,
			data = root,
		})
	end

	return children
end

function LuauHeapView:createTabSelector(size, position)
	local function onTabSelected(activeTab) -- 1 equivalent call inferred from this helper
		self:setState({ activeTab = activeTab })
	end

	local function createButton(activeTab, text, p)
		return Roact.createElement(BoxButton, {
			text = text,
			size = UDim2.new(0, TabButtonWidth, 0, TabButtonHeight),
			pos = UDim2.new(0, TabButtonWidth * p, 0, 0),
			onClicked = function()
				onTabSelected(activeTab) -- inferred equivalent call
			end,
		})
	end

	local function createHighlight(activeTab, p)
		if self.state.activeTab == activeTab then
			return (Roact.createElement("Frame", {
				Size = UDim2.new(0, TabButtonWidth, 0, TabHighlightHeight),
				Position = UDim2.new(0, TabButtonWidth * p, 0, TabButtonHeight - TabHighlightHeight),
				BorderSizePixel = 0,
				BackgroundColor3 = Constants.Color.HighlightBlue,
				ZIndex = 10,
			}))
		end
		return nil
	end

	if game:GetEngineFeature("UnparentedInstances") then
		return Roact.createElement("Frame", {
			Size = size,
			Position = position,
			BackgroundTransparency = 1,
		}, {
			Graph = createButton("graph", "Graph", 0),
			GraphHighlight = createHighlight("graph", 0),

			Tags = createButton("tag", "Object Tags", 1),
			TagHighlight = createHighlight("tag", 1),

			Memcat = createButton("memcat", "Memory Categories", 2),
			MemcatHighlight = createHighlight("memcat", 2),

			Userdata = createButton("userdata", "Object Classes", 3),
			UserdataHighlight = createHighlight("userdata", 3),

			Refs = createButton("UniqueRefs", "Unique References", 4),
			RefHighlight = createHighlight("UniqueRefs", 4),

			UnparentedInstances = createButton("UnparentedRefs", "Unparented Instances", 5),
			UnparentedHighlight = createHighlight("UnparentedRefs", 5),
		})
	end
	return Roact.createElement("Frame", {
		Size = size,
		Position = position,
		BackgroundTransparency = 1,
	}, {
		Graph = createButton("graph", "Graph", 0),
		GraphHighlight = createHighlight("graph", 0),

		Tags = createButton("tag", "Object Tags", 1),
		TagHighlight = createHighlight("tag", 1),

		Memcat = createButton("memcat", "Memory Categories", 2),
		MemcatHighlight = createHighlight("memcat", 2),

		Userdata = createButton("userdata", "Object Classes", 3),
		UserdataHighlight = createHighlight("userdata", 3),

		Refs = createButton("refs", "Unique References", 4),
		RefHighlight = createHighlight("refs", 4),

		UnparentedInstances = createButton("UnparentedRefs", "Unparented Instances", 5),
		UnparentedHighlight = createHighlight("UnparentedRefs", 5),
	})
end

function LuauHeapView:createStatsTableHeader(yScale, yOffset, headers)
	return Roact.createElement("Frame", {
		Size = UDim2.new(1 - SnapshotWidth, 0, 0, HeaderFrameHeight),
		Position = UDim2.new(SnapshotWidth, 0, yScale, yOffset),
		BackgroundTransparency = 1,
	}, {
		First = if headers[1]
			then Roact.createElement(HeaderButton, {
				text = headers[1],
				size = UDim2.new(1 - ValueCellWidth * 2, -ValuePadding - CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(0, CellPadding, 0, 0),
				sortfunction = self.onSortChanged,
			})
			else nil,

		Second = if headers[2]
			then Roact.createElement(HeaderButton, {
				text = headers[2],
				size = UDim2.new(ValueCellWidth, -CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(1 - ValueCellWidth * 2, ValuePadding, 0, 0),
				sortfunction = self.onSortChanged,
			})
			else nil,

		Third = if headers[3]
			then Roact.createElement(HeaderButton, {
				text = headers[3],
				size = UDim2.new(ValueCellWidth, -CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(1 - ValueCellWidth, ValuePadding, 0, 0),
				sortfunction = self.onSortChanged,
			})
			else nil,

		TopHorizontal = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		}),
		LowerHorizontal = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, LineWidth),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		}),
		Vertical1 = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = UDim2.new(1 - ValueCellWidth, 0, 0, 0),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		}),
		Vertical2 = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = UDim2.new(1 - ValueCellWidth * 2, 0, 0, 0),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		}),
	})
end

function LuauHeapView:init()
	self.state = { activeTab = "graph" }

	if FFlagLuauHeapProfilerFoundationUI then
		self.state.viewportSize = Vector2.zero
		function self.onViewportSizeChanged(guiObject)
			self:setState({ viewportSize = guiObject.AbsoluteSize })
		end
		self.state.detailsSize = Vector2.zero
		self.state.tabRowHeight = 0
		function self.onTabRowSizeChanged(guiObject)
			self:setState({ tabRowHeight = guiObject.AbsoluteSize.Y })
		end
		function self.onDetailsSizeChanged(guiObject)
			self:setState({ detailsSize = guiObject.AbsoluteSize })
		end
		function self.onTabActivated(activeTab)
			self:setState({ activeTab = activeTab })
		end
		function self.onExitComparison()
			self.props.dispatchSetLuauHeapCompareSnapshot(0)
		end
	end
end

function LuauHeapView:renderFoundationSnapshotList()
	local children = {}
	for layoutOrder in self.props.data do
		local flag = self.props.activeSnapshot == layoutOrder
		local flag2 = self.props.compareSnapshot == layoutOrder

		children[tostring(layoutOrder)] = Roact.createElement(Foundation.View, {
			tag = "col gap-xsmall size-full-0 auto-y padding-small radius-small",
			backgroundStyle = if flag then self.props.tokens.Color.Surface.Surface_300 else nil,
			LayoutOrder = layoutOrder,
			testId = `--luau-heap-snapshot-{layoutOrder}`,
		}, {
			Select = Roact.createElement(Foundation.Button, {
				text = `Snapshot #{layoutOrder}`,
				variant =
					if flag then Foundation.Enums.ButtonVariant.SoftEmphasis else Foundation.Enums.ButtonVariant.Utility,
				size = Foundation.Enums.InputSize.XSmall,
				width = UDim.new(1, 0),
				onActivated = function()
					self.props.dispatchSetLuauHeapActiveSnapshot(layoutOrder)
				end,
				LayoutOrder = 1,
				testId = `--luau-heap-select-{layoutOrder}`,
			}),
			Role = if flag
				then Roact.createElement(Foundation.Text, {
					Text = "Active",
					tag = "size-full-0 auto-y text-caption-small text-align-x-center content-emphasis",
					LayoutOrder = 2,
				})
				else nil,

			Compare = if flag2 or not flag
				then Roact.createElement(Foundation.Button, {
					text = flag2 and "Baseline - Exit" or "Compare",
					variant = if flag2
						then Foundation.Enums.ButtonVariant.Standard
						else Foundation.Enums.ButtonVariant.Utility,
					size = Foundation.Enums.InputSize.XSmall,
					width = UDim.new(1, 0),
					onActivated = if flag2
						then self.onExitComparison
						else function()
							self.props.dispatchSetLuauHeapCompareSnapshot(layoutOrder)
						end,
					LayoutOrder = 3,
					testId = flag2 and "--luau-heap-exit-comparison" or `--luau-heap-compare-{layoutOrder}`,
				})
				else nil,
		})
	end

	return children
end

function LuauHeapView:render()
	if FFlagLuauHeapProfilerFoundationUI then
		local tokens = self.props.tokens
		local entry = v[self.state.activeTab]
		local data = self.props.data[self.props.activeSnapshot]
		local entry2 = self.props.data[self.props.compareSnapshot]
		local emptyStateText = getEmptyStateText(data, entry2, self.state.activeTab, self.props.searchTerm)

		local tabs = {
			{ id = "graph", text = "Graph" },
			{ id = "tag", text = "Object Tags" },
			{ id = "memcat", text = "Memory Categories" },
			{ id = "userdata", text = "Object Classes" },
			{
				id = game:GetEngineFeature("UnparentedInstances") and "UniqueRefs" or "refs",
				text = "Unique References",
			},
		}

		if game:GetEngineFeature("UnparentedInstances") then
			table.insert(tabs, { id = "UnparentedRefs", text = "Unparented Instances" })
		end

		local text = "Heap view"
		for _, tab in tabs do
			if tab.id == self.state.activeTab then
				text = tab.text
				break
			end
		end

		local scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		}
		local layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}
		local children = {}

		for column, text2 in entry.headers do
			children[tostring(column)] = Roact.createElement(FoundationHeapCell, {
				text = text2,
				column = column,
				columnCount = #entry.headers,
				isHeader = true,
			})
		end

		return Roact.createElement(Foundation.View, {
			Size = self.props.size,
			LayoutOrder = self.props.layoutOrder,
			tag = "row fill gap-small clip",
			onAbsoluteSizeChanged = self.onViewportSizeChanged,
			testId = "--luau-heap-content",
		}, {
			Sidebar = Roact.createElement(Foundation.View, {
				Size = UDim2.fromScale(SnapshotWidth, 1),
				tag = "col gap-small padding-small radius-small bg-surface-200",
				sizeConstraint = {
					MinSize = Vector2.new(tokens.Size.Size_2400 + tokens.Size.Size_1600, 0),
					MaxSize = Vector2.new(tokens.Size.Size_2400 * 3, math.huge),
				},
				LayoutOrder = 1,
				testId = "--luau-heap-sidebar",
			}, {
				Title = Roact.createElement(Foundation.Text, {
					Text = "Snapshots",
					tag = "size-full-0 auto-y text-label-small content-default",
					LayoutOrder = 1,
				}),
				Create = Roact.createElement(Foundation.Button, {
					text = "Create Snapshot",
					isLoading = self.props.captureTarget ~= nil,
					onActivated = self.props.onCreateSnapshot,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					size = Foundation.Enums.InputSize.XSmall,
					width = UDim.new(1, 0),
					LayoutOrder = 2,
					testId = "--luau-heap-capture",
				}),
				Error = if self.props.captureError
					then Roact.createElement(Foundation.ScrollView, {
						Size = UDim2.new(1, 0, 0, math.min(tokens.Size.Size_1600, self.state.viewportSize.Y * 0.2)),
						scroll = scroll,
						LayoutOrder = 3,
						testId = "--luau-heap-capture-error",
					}, {
						Text = Roact.createElement(Foundation.Text, {
							Text = self.props.captureError,
							tag = "size-full-0 auto-y text-caption-small text-wrap text-align-y-top content-alert",
						}),
					})
					else nil,

				Snapshots = Roact.createElement(Foundation.ScrollView, {
					tag = "fill size-full-0",
					scroll = scroll,
					layout = layout,
					LayoutOrder = 4,
					testId = "--luau-heap-snapshots",
				}, self:renderFoundationSnapshotList()),
				Clear = Roact.createElement(Foundation.Button, {
					text = "Clear Snapshots",
					onActivated = self.props.onClearSnapshots,
					isDisabled = #self.props.data == 0,
					variant = Foundation.Enums.ButtonVariant.Standard,
					size = Foundation.Enums.InputSize.XSmall,
					width = UDim.new(1, 0),
					LayoutOrder = 5,
					testId = "--luau-heap-clear",
				}),
			}),
			Details = Roact.createElement(Foundation.View, {
				tag = "col fill gap-small size-0-full clip",
				LayoutOrder = 2,
				testId = "--luau-heap-details",
				onAbsoluteSizeChanged = self.onDetailsSizeChanged,
			}, {
				TabRow = Roact.createElement(Foundation.View, {
					tag = "row align-y-center gap-small size-full-0 auto-y",
					LayoutOrder = 1,
					testId = "--luau-heap-tab-row",
					onAbsoluteSizeChanged = self.onTabRowSizeChanged,
				}, {
					TabsContainer = Roact.createElement(
						Foundation.View,
						{ tag = "fill size-0-0 auto-y", LayoutOrder = 1 },
						{
							Tabs = Roact.createElement(Foundation.Tabs, {
								tabs = tabs,
								activeTabId = self.state.activeTab,
								onActivated = self.onTabActivated,
								size = Foundation.Enums.InputSize.XSmall,
								fillBehavior = Foundation.Enums.FillBehavior.Fit,
								LayoutOrder = 1,
								testId = "--luau-heap-tabs",
							}),
						}
					),
					HelpContainer = Roact.createElement(
						Foundation.View,
						{ tag = "auto-xy", LayoutOrder = 2 },
						{
							Help = Roact.createElement(LuauHeapHelpContainer, {
								key = self.state.activeTab,
								title = text,
								text = entry.hint,
								viewportSize = Vector2.new(
									self.state.detailsSize.X,
									math.max(0, self.state.detailsSize.Y - self.state.tabRowHeight - tokens.Gap.Small)
								),
							}),
						}
					),
				}),
				Headers = Roact.createElement(
					Foundation.View,
					{ tag = "row size-full-600 bg-surface-200", LayoutOrder = 3, testId = "--luau-heap-headers" },
					children
				),
				Entries = Roact.createElement(
					Foundation.ScrollView,
					{
						tag = "fill size-full-0",
						scroll = scroll,
						layout = layout,
						LayoutOrder = 4,
						testId = "--luau-heap-entries",
					},
					if emptyStateText then {
						Empty = Roact.createElement(Foundation.Text, {
							Text = emptyStateText,
							tag = "size-full-0 auto-y padding-small text-body-small text-wrap text-align-x-center content-muted",
						}),
					} else entry.initFragmentSource(self)
				),
			}),
		})
	end

	local layoutOrder = self.props.layoutOrder
	local size = self.props.size
	local children

	local entry = v[self.state.activeTab]

	if not self.props.data or #self.props.data == 0 then
		children = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Text = "Capture a Snapshot to view details",
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		})
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		SnapshotHeader = Roact.createElement(HeaderButton, {
			text = "Snapshots",
			size = UDim2.new(SnapshotWidth, -CellPadding, 0, HeaderFrameHeight),
			pos = UDim2.new(0, CellPadding, 0, 0),
		}),

		Snapshots = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(SnapshotWidth, -4, 1, -HeaderFrameHeight),
			Position = UDim2.new(0, 2, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
			VerticalScrollBarInset = Enum.ScrollBarInset.None,
			ScrollBarThickness = 5,
			CanvasSize = UDim2.fromScale(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Stroke = Roact.createElement("UIStroke", {
				Thickness = 2,
				Color = Color3.new(0.6, 0.6, 0.6),
			}),
			Children = Roact.createFragment(self:renderSnapshotList()),
		}),

		Tabs = self:createTabSelector(
			UDim2.new(1 - SnapshotWidth, 0, 0, TabsHeight),
			UDim2.new(SnapshotWidth, 0, 0, 0)
		),

		Hint = Roact.createElement("TextLabel", {
			Size = UDim2.new(1 - SnapshotWidth, 0, 0, TableHintHeight),
			Position = UDim2.new(SnapshotWidth, 0, 0, TabsHeight),
			Text = entry.hint,
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
		}),

		Headers = self:createStatsTableHeader(0, TabsHeight + TableHintHeight, entry.headers),

		Entries = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(1 - SnapshotWidth, 0, 1, -(TabsHeight + TableHintHeight + HeaderFrameHeight)),
			Position = UDim2.new(SnapshotWidth, 0, 0, TabsHeight + TableHintHeight + HeaderFrameHeight),
			BackgroundTransparency = 1,
			VerticalScrollBarInset = Enum.ScrollBarInset.None,
			ScrollBarThickness = 5,
			CanvasSize = UDim2.fromScale(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Children = children or Roact.createFragment(entry.initFragmentSource(self)),
		}),
	})
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetLuauHeapActiveSnapshot = function(layoutOrder: number)
			callback(SetLuauHeapActiveSnapshot(layoutOrder))
		end,
		dispatchSetLuauHeapCompareSnapshot = function(p: number)
			callback(SetLuauHeapCompareSnapshot(p))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(LuauHeapView)