local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local Otter = InGameMenuDependencies.Otter
local t = InGameMenuDependencies.t

local parent = script.Parent.Parent

local BlurredModalPortal = require(script.Parent.BlurredModalPortal)
local Pages = require(script.Parent.Pages)

local Constants = require(script.Parent.Parent.Resources.Constants)

local components = {}
for k, page in pairs(Pages.pagesByKey) do
	components[k] = require(page.component)
end

local withLocalization = require(parent.Localization.withLocalization)

local PageContainer = Roact.PureComponent:extend("PageContainer")
PageContainer.validateProps = t.strictInterface({
	currentPage = t.string,
	visible = t.boolean,
	controllerBarHeight = t.number,
	controllerBarCount = t.number,
})

function PageContainer:init(p)
	function self.onContainerRendered(p, currentPage)
		if p then
			local selectionParentName = self.getSelectionParentNameFromKey(currentPage)
			GuiService:RemoveSelectionGroup(selectionParentName)
			GuiService:AddSelectionParent(selectionParentName, p)
		end
	end

	function self.getSelectionParentNameFromKey(p)
		return p .. "_IGMPageSelectionGroup"
	end

	local bindings = {}
	local dict = {}
	local byCurrentPage = {}
	self.pagePositions = {}
	self.pageVisibilities = {}
	for currentPage, _ in pairs(Pages.pagesByKey) do
		local v = if p.currentPage == currentPage then 1 else 0
		bindings[currentPage], dict[currentPage] = Roact.createBinding(v)
		byCurrentPage[currentPage] = v

		self.pagePositions[currentPage] = bindings[currentPage]:map(function(value)
			return UDim2.new(value - 1, 0, 0, 0)
		end)

		self.pageVisibilities[currentPage] = bindings[currentPage]:map(function(value): boolean
			if value == 0 or value == 1.25 then
				return false
			end
			return true
		end)
	end

	self.pageMotor = Otter.createGroupMotor(byCurrentPage)
	self.pageMotor:onStep(function(items)
		for k, item in pairs(items) do
			dict[k](item)
		end
	end)
end

function PageContainer:render()
	local children = {}

	for currentPage, page in pairs(Pages.pagesByKey) do
		local visible = self.pageVisibilities[currentPage]

		children[currentPage] = withLocalization({ title = page.title })(function(p)
			if not page.isModal then
				return Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					Position = self.pagePositions[currentPage],
					BackgroundTransparency = 1,
					ZIndex = page.navigationDepth,
					Visible = visible,
					[Roact.Ref] = function(p)
						self.onContainerRendered(p, currentPage)
					end,
				}, {
					Page = Roact.createElement(components[currentPage], {
						pageTitle = page.title and p.title,
					}),
				})
			end
			return Roact.createElement(BlurredModalPortal, {
				Enabled = self.props.currentPage == currentPage,
			}, {
				ModalPageContent = Roact.createElement(components[currentPage], {
					pageTitle = p.title,
				}),
			})
		end)
	end

	local yOffset = self.props.controllerBarCount > 0 and -1 * Constants.ControllerBarHeight or nil
	return Roact.createElement("Frame", {
		Size = UDim2.new(0, 400, 1, yOffset),
		Position = UDim2.new(0, 64, 0, 0),
		BackgroundTransparency = 1,
		Visible = self.props.visible,
		ClipsDescendants = true,
	}, children)
end

function PageContainer:didUpdate(p, _)
	local currentPage = p.currentPage
	local propsCurrentPage = self.props.currentPage

	if currentPage ~= propsCurrentPage then
		local isModal = Pages.pagesByKey[propsCurrentPage].isModal
		local isModal2 = Pages.pagesByKey[currentPage].isModal
		if isModal or isModal2 then
			return
		end

		if Pages.pagesByKey[currentPage].navigationDepth < Pages.pagesByKey[propsCurrentPage].navigationDepth then
			if not isModal then
				self.pageMotor:setGoal({
					[currentPage] = Otter.spring(1.25, { frequency = 2.5 }),
				})
			end
		elseif Pages.pagesByKey[currentPage].navigationDepth == Pages.pagesByKey[propsCurrentPage].navigationDepth then
			self.pageMotor:setGoal({
				[currentPage] = Otter.spring(0, { frequency = 2.5 }),
			})
		else
			local goal = {}
			local currentPage2 = currentPage
			while currentPage2 ~= nil and currentPage2 ~= propsCurrentPage do
				goal[currentPage2] = Otter.spring(0, { frequency = 3.5 })
				currentPage2 = Pages.pagesByKey[currentPage2].parentPage
			end

			self.pageMotor:setGoal(goal)
		end

		self.pageMotor:setGoal({
			[propsCurrentPage] = Otter.spring(1, { frequency = 2.5 }),
		})
	end
end

function PageContainer:willUnmount()
	for k, page in pairs(Pages.pagesByKey) do
		if not page.isModal then
			local selectionParentName = self.getSelectionParentNameFromKey(k)
			GuiService:RemoveSelectionGroup(selectionParentName)
		end
	end
end

return RoactRodux.UNSTABLE_connect2(function(data)
	return {
		currentPage = data.menuPage,
		visible = data.isMenuOpen,
		controllerBarHeight = data.controllerBarHeight,
		controllerBarCount = data.controllerBarCount,
	}
end)(PageContainer)