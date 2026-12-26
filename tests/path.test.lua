local test = require("lde-test")
local path = require("path")

local sep = path.separator

test.it("basename returns the last component", function()
	test.equal(path.basename("/foo/bar/baz.lua"), "baz.lua")
	test.equal(path.basename("/foo/bar/"), "")
	test.equal(path.basename("file.txt"), "file.txt")
	test.equal(path.basename(""), "")
end)

test.it("extension returns the file extension", function()
	test.equal(path.extension("file.lua"), "lua")
	test.equal(path.extension("archive.tar.gz"), "gz")
	test.equal(path.extension("noext"), "")
	test.equal(path.extension(".hidden"), "")
end)

test.it("dirname returns the parent directory", function()
	test.equal(path.dirname("/foo/bar/baz.lua"), "/foo/bar")
	test.equal(path.dirname("/foo"), "/")
	test.equal(path.dirname("file.txt"), ".")
end)

test.it("isAbsolute detects absolute paths", function()
	test.truthy(path.isAbsolute("/foo/bar"))
	test.falsy(path.isAbsolute("foo/bar"))
	test.falsy(path.isAbsolute("./foo"))
end)

test.it("parts iterates path segments", function()
	local parts = {}
	for p in path.parts("/foo/bar/baz") do parts[#parts + 1] = p end
	test.deepEqual(parts, { "foo", "bar", "baz" })
end)

test.it("root returns root of absolute path", function()
	test.equal(path.root(sep .. "foo"), sep)
	test.falsy(path.root("foo/bar"))
end)

test.it("normalize resolves dots and double dots", function()
	test.equal(path.normalize("foo/bar/../baz"), "foo" .. sep .. "baz")
	test.equal(path.normalize("foo/./bar"), "foo" .. sep .. "bar")
	test.equal(path.normalize("foo/bar/../../baz"), "baz")
	test.equal(path.normalize("."), ".")
	test.equal(path.normalize(""), ".")
end)

test.it("normalize preserves absolute root", function()
	test.equal(path.normalize(sep .. "foo" .. sep .. ".." .. sep .. "bar"), sep .. "bar")
end)

test.it("normalize collapses trailing double dots on relative paths", function()
	test.equal(path.normalize("../foo"), ".." .. sep .. "foo")
end)

test.it("resolve returns normalized absolute path", function()
	test.equal(path.resolve(sep .. "a" .. sep .. "b", "c"), sep .. "a" .. sep .. "b" .. sep .. "c")
	test.equal(path.resolve(sep .. "a" .. sep .. "b", ".." .. sep .. "c"), sep .. "a" .. sep .. "c")
	test.equal(path.resolve(sep .. "a", sep .. "b"), sep .. "b")
end)

test.it("join concatenates with separator", function()
	test.equal(path.join("foo", "bar", "baz"), "foo" .. sep .. "bar" .. sep .. "baz")
	test.equal(path.join("a"), "a")
end)

test.it("relative computes relative path between directories", function()
	test.equal(path.relative(sep .. "a" .. sep .. "b", sep .. "a" .. sep .. "c"), ".." .. sep .. "c")
	test.equal(path.relative(sep .. "a", sep .. "a"), ".")
	test.equal(path.relative(sep .. "a" .. sep .. "b", sep .. "a" .. sep .. "b" .. sep .. "c"), "c")
	test.equal(path.relative(sep .. "a" .. sep .. "b" .. sep .. "c", sep .. "a"), ".." .. sep .. "..")
end)

test.it("a backslash separates on Windows only", function()
	if sep == "\\" then
		test.equal(path.basename("a\\b/c\\d"), "d")
		test.equal(path.dirname("a/b\\c"), "a/b")
		test.truthy(path.isAbsolute("C:/a"))
		test.truthy(path.isAbsolute("C:\\a"))
		test.equal(path.normalize("C:/a/../b"), "C:\\b")
		test.equal(path.normalize("/a/b"), "\\a\\b")
	else
		test.equal(path.basename("a/b\\c"), "b\\c")
		test.equal(path.dirname("a\\b"), ".")
		test.equal(path.normalize("a\\..\\b"), "a\\..\\b")
	end
end)

