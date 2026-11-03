import Foundation
import Testing
@testable import Weaver

@Suite("Grid Tests")
struct GridTests {
    
    @Test func initEmpty() {
        let emptyGrid = Grid<Int>([])
        #expect(emptyGrid.isEmpty)
        #expect(emptyGrid.rowCount == 0)
        #expect(emptyGrid.columnCount == 0)
        #expect(emptyGrid.iMax == -1)
        #expect(emptyGrid.jMax == -1)
        #expect(emptyGrid.points.isEmpty)
        #expect(!emptyGrid.contains(point: Point(i: 0, j: 0)))
        #expect(emptyGrid.adjacent(to: Point(i: 0, j: 0)).isEmpty)
        
        let emptyRowsGrid = Grid<Int>([[]])
        #expect(emptyRowsGrid.isEmpty)
        #expect(emptyRowsGrid.points.isEmpty)
    }
    
    @Test func dimensionsAndPoints() {
        let matrix = [
            [1, 2, 3, 4],
            [5, 6, 7, 8],
            [9, 10, 11, 12]
        ]
        let grid = Grid(matrix)
        
        #expect(!grid.isEmpty)
        #expect(grid.rowCount == 3)
        #expect(grid.columnCount == 4)
        #expect(grid.iMax == 2)
        #expect(grid.jMax == 3)
        #expect(grid.points.count == 12)
        #expect(grid.points.first == Point(i: 0, j: 0))
        #expect(grid.points.last == Point(i: 2, j: 3))
    }
    
    @Test func coordinateIndexing() {
        let matrix = [
            ["a", "b", "c"],
            ["d", "e", "f"]
        ]
        let grid = Grid(matrix)
        
        #expect(grid[Point(i: 0, j: 0)] == "a")
        #expect(grid[Point(i: 1, j: 2)] == "f")
        #expect(grid[0, 1] == "b")
        #expect(grid[1, 0] == "d")
        #expect(grid.value(at: Point(i: 0, j: 2)) == "c")
        #expect(grid.value(atRow: 1, column: 1) == "e")
    }
    
    @Test func boundsValidationAndSafeIndexing() {
        let matrix = [
            [10, 20],
            [30, 40]
        ]
        let grid = Grid(matrix)
        
        #expect(grid.contains(point: Point(i: 0, j: 0)))
        #expect(grid.contains(point: Point(i: 1, j: 1)))
        #expect(grid.contains(i: 0, j: 1))
        
        // Out-of-bounds checks
        #expect(!grid.contains(point: Point(i: -1, j: 0)))
        #expect(!grid.contains(point: Point(i: 0, j: -1)))
        #expect(!grid.contains(point: Point(i: 2, j: 0)))
        #expect(!grid.contains(point: Point(i: 0, j: 2)))
        #expect(!grid.contains(i: -1, j: -1))
        
        // Safe subscripting
        #expect(grid[safe: Point(i: 0, j: 1)] == 20)
        #expect(grid[safe: Point(i: 2, j: 0)] == nil)
        #expect(grid[safeRow: 1, column: 0] == 30)
        #expect(grid[safeRow: -1, column: 0] == nil)
        #expect(grid[safeRow: 0, column: 5] == nil)
    }
    
    @Test func neighborQueriesOrthogonal() {
        let matrix = [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9]
        ]
        let grid = Grid(matrix)
        
        // Top-left corner (0, 0): adjacent should be (1, 0) and (0, 1)
        let cornerNeighbors = Set(grid.adjacent(to: Point(i: 0, j: 0)))
        #expect(cornerNeighbors == [Point(i: 1, j: 0), Point(i: 0, j: 1)])
        
        // Bottom-right corner (2, 2): adjacent should be (1, 2) and (2, 1)
        let brNeighbors = Set(grid.adjacent(to: Point(i: 2, j: 2)))
        #expect(brNeighbors == [Point(i: 1, j: 2), Point(i: 2, j: 1)])
        
        // Top edge (0, 1): adjacent should be (1, 1), (0, 0), (0, 2)
        let topEdgeNeighbors = Set(grid.adjacent(to: Point(i: 0, j: 1)))
        #expect(topEdgeNeighbors == [Point(i: 1, j: 1), Point(i: 0, j: 0), Point(i: 0, j: 2)])
        
        // Interior (1, 1): adjacent should be (0, 1), (2, 1), (1, 0), (1, 2)
        let interiorNeighbors = Set(grid.adjacent(to: Point(i: 1, j: 1)))
        #expect(interiorNeighbors == [
            Point(i: 0, j: 1),
            Point(i: 2, j: 1),
            Point(i: 1, j: 0),
            Point(i: 1, j: 2)
        ])
        
        // 1x1 grid
        let singleCellGrid = Grid([[42]])
        #expect(singleCellGrid.adjacent(to: Point(i: 0, j: 0)).isEmpty)
        
        // Out-of-bounds point returns empty list
        #expect(grid.adjacent(to: Point(i: 5, j: 5)).isEmpty)
    }
    
    @Test func neighborQueriesDiagonals() {
        let matrix = [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9]
        ]
        let grid = Grid(matrix)
        
        // Interior with diagonals: 8 neighbors
        let allNeighbors = Set(grid.adjacent(to: Point(i: 1, j: 1), includingDiagonals: true))
        #expect(allNeighbors.count == 8)
        #expect(allNeighbors.contains(Point(i: 0, j: 0)))
        #expect(allNeighbors.contains(Point(i: 0, j: 2)))
        #expect(allNeighbors.contains(Point(i: 2, j: 0)))
        #expect(allNeighbors.contains(Point(i: 2, j: 2)))
        
        // Corner with diagonals: 3 neighbors (right, down, down-right)
        let cornerWithDiagonals = Set(grid.adjacent(to: Point(i: 0, j: 0), includingDiagonals: true))
        #expect(cornerWithDiagonals == [Point(i: 1, j: 0), Point(i: 0, j: 1), Point(i: 1, j: 1)])
    }
    
    @Test func cellMutations() {
        var grid = Grid([
            [1, 2],
            [3, 4]
        ])
        
        grid[Point(i: 0, j: 1)] = 99
        #expect(grid[Point(i: 0, j: 1)] == 99)
        #expect(grid[0, 1] == 99)
        
        grid[1, 0] = 77
        #expect(grid[1, 0] == 77)
        #expect(grid[Point(i: 1, j: 0)] == 77)
    }
    
    @Test func rowAndColumnAccessAndMutation() {
        var grid = Grid([
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9]
        ])
        
        #expect(grid.row(0) == [1, 2, 3])
        #expect(grid.row(1) == [4, 5, 6])
        #expect(grid.row(2) == [7, 8, 9])
        #expect(grid.row(3) == nil)
        #expect(grid.row(-1) == nil)
        
        #expect(grid.column(0) == [1, 4, 7])
        #expect(grid.column(1) == [2, 5, 8])
        #expect(grid.column(2) == [3, 6, 9])
        #expect(grid.column(3) == nil)
        #expect(grid.column(-1) == nil)
        
        // Mutate row
        grid.setRow(1, to: [40, 50, 60])
        #expect(grid.row(1) == [40, 50, 60])
        #expect(grid[1, 0] == 40)
        #expect(grid[1, 1] == 50)
        #expect(grid[1, 2] == 60)
        
        // Mismatched row length is safely ignored
        grid.setRow(1, to: [1, 2])
        #expect(grid.row(1) == [40, 50, 60])
        
        // Mutate column
        grid.setColumn(0, to: [100, 200, 300])
        #expect(grid.column(0) == [100, 200, 300])
        #expect(grid[0, 0] == 100)
        #expect(grid[1, 0] == 200)
        #expect(grid[2, 0] == 300)
        
        // Mismatched column length is safely ignored
        grid.setColumn(0, to: [1])
        #expect(grid.column(0) == [100, 200, 300])
    }
    
    @Test func pointProperties() {
        let p1 = Point(i: 2, j: 3)
        let p2 = Point(i: 2, j: 3)
        let p3 = Point(i: 4, j: 5)
        
        #expect(p1 == p2)
        #expect(p1 != p3)
        #expect(p1.description == "(2, 3)")
        
        var pointSet: Set<Point> = []
        pointSet.insert(p1)
        pointSet.insert(p2)
        #expect(pointSet.count == 1)
        
        var dict: [Point: String] = [:]
        dict[p1] = "origin"
        #expect(dict[p2] == "origin")
    }
}
