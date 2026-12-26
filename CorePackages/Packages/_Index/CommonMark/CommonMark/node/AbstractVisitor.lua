local CommonMark = script:FindFirstAncestor("CommonMark")
local BlockQuote = require(CommonMark.node.BlockQuote)
local BulletList = require(CommonMark.node.BulletList)
local Code = require(CommonMark.node.Code)
local CustomBlock = require(CommonMark.node.CustomBlock)
local CustomNode = require(CommonMark.node.CustomNode)
local Document = require(CommonMark.node.Document)
local Emphasis = require(CommonMark.node.Emphasis)
local FencedCodeBlock = require(CommonMark.node.FencedCodeBlock)
local HardLineBreak = require(CommonMark.node.HardLineBreak)
local Heading = require(CommonMark.node.Heading)
local HtmlBlock = require(CommonMark.node.HtmlBlock)
local HtmlInline = require(CommonMark.node.HtmlInline)
local Image = require(CommonMark.node.Image)
local IndentedCodeBlock = require(CommonMark.node.IndentedCodeBlock)
local Link = require(CommonMark.node.Link)
local LinkReferenceDefinition = require(CommonMark.node.LinkReferenceDefinition)
local ListItem = require(CommonMark.node.ListItem)
local Node = require(CommonMark.node.Node)
local OrderedList = require(CommonMark.node.OrderedList)
local Paragraph = require(CommonMark.node.Paragraph)
local SoftLineBreak = require(CommonMark.node.SoftLineBreak)
local StrongEmphasis = require(CommonMark.node.StrongEmphasis)
local Text = require(CommonMark.node.Text)
local ThematicBreak = require(CommonMark.node.ThematicBreak)

local AbstractVisitor = {}
AbstractVisitor.__index = AbstractVisitor

function AbstractVisitor:visitBlockQuote(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitBulletList(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitCode(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitDocument(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitEmphasis(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitFencedCodeBlock(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitHardLineBreak(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitHeading(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitThematicBreak(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitHtmlInline(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitHtmlBlock(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitImage(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitIndentedCodeBlock(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitLink(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitListItem(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitOrderedList(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitParagraph(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitSoftLineBreak(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitStrongEmphasis(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitText(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitLinkReferenceDefinition(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitCustomBlock(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitCustomNode(node)
	self:visitChildren(node)
end

function AbstractVisitor:visitChildren(node)
	local firstChild = node:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		firstChild:accept(self)
		firstChild = nextNode
	end
end

return AbstractVisitor