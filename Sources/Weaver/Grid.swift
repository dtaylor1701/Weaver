import Foundation

/// A 2D integer coordinate representing a cell position in a `Grid`.
public struct Point: Hashable, Sendable, CustomStringConvertible {
    public let i: Int
    public let j: Int
    
    public init(i: Int, j: Int) {
        self.i = i
        self.j = j
    }
    
    public var description: String {
        "(\(i), \(j))"
    }
}

/// A 2D matrix data structure providing coordinate-based subscripting, bounds checking,
/// neighbor queries, and row/column mutations.
public struct Grid<T> {
    public let iMax: Int
    public let jMax: Int
    public var values: [[T]]
    public let points: [Point]
    
    /// Total number of rows in the grid.
    public var rowCount: Int {
        values.count
    }
    
    /// Total number of columns in the grid.
    public var columnCount: Int {
        values.first?.count ?? 0
    }
    
    /// Returns `true` if the grid contains no cells.
    public var isEmpty: Bool {
        rowCount == 0 || columnCount == 0
    }
    
    /// Initializes a grid with a 2D array of values.
    public init(_ values: [[T]] = []) {
        self.values = values
        if values.isEmpty || values[0].isEmpty {
            self.iMax = -1
            self.jMax = -1
            self.points = []
            return
        }
        
        let iMax = values.count - 1
        let jMax = values[0].count - 1
        self.iMax = iMax
        self.jMax = jMax
        
        var result: [Point] = []
        result.reserveCapacity(values.count * values[0].count)
        for i in 0...iMax {
            for j in 0...jMax {
                result.append(Point(i: i, j: j))
            }
        }
        self.points = result
    }
    
    // MARK: - Subscripts & Indexing
    
    /// Accesses or modifies the value at the specified coordinate `Point`.
    public subscript(point: Point) -> T {
        get {
            return value(at: point)
        }
        set {
            values[point.i][point.j] = newValue
        }
    }
    
    /// Accesses or modifies the value at row `i` and column `j`.
    public subscript(i: Int, j: Int) -> T {
        get {
            return values[i][j]
        }
        set {
            values[i][j] = newValue
        }
    }
    
    /// Safely accesses the value at `point`, returning `nil` if out of bounds.
    public subscript(safe point: Point) -> T? {
        guard contains(point: point) else { return nil }
        return values[point.i][point.j]
    }
    
    /// Safely accesses the value at row `i` and column `j`, returning `nil` if out of bounds.
    public subscript(safeRow i: Int, column j: Int) -> T? {
        guard contains(i: i, j: j) else { return nil }
        return values[i][j]
    }
    
    /// Returns the value at the given `point`.
    public func value(at point: Point) -> T {
        return values[point.i][point.j]
    }
    
    /// Returns the value at row `i` and column `j`.
    public func value(atRow i: Int, column j: Int) -> T {
        return values[i][j]
    }
    
    // MARK: - Bounds Validation
    
    /// Checks whether the given coordinate `point` is within grid bounds.
    public func contains(point: Point) -> Bool {
        contains(i: point.i, j: point.j)
    }
    
    /// Checks whether row `i` and column `j` are within grid bounds.
    public func contains(i: Int, j: Int) -> Bool {
        i >= 0 && i <= iMax && j >= 0 && j <= jMax
    }
    
    // MARK: - Neighbor Queries
    
    /// Returns the adjacent points to the given `point`.
    /// - Parameters:
    ///   - point: The origin point.
    ///   - includingDiagonals: If `true`, returns 8-way neighbors; if `false` (default), returns 4-way orthogonal neighbors.
    public func adjacent(to point: Point, includingDiagonals: Bool = false) -> [Point] {
        guard contains(point: point) else { return [] }
        var result: [Point] = []
        
        let i = point.i
        let j = point.j
        
        if i > 0 {
            result.append(Point(i: i - 1, j: j))
        }
        
        if i < iMax {
            result.append(Point(i: i + 1, j: j))
        }
        
        if j > 0 {
            result.append(Point(i: i, j: j - 1))
        }
        
        if j < jMax {
            result.append(Point(i: i, j: j + 1))
        }
        
        if includingDiagonals {
            if i > 0 && j > 0 {
                result.append(Point(i: i - 1, j: j - 1))
            }
            if i > 0 && j < jMax {
                result.append(Point(i: i - 1, j: j + 1))
            }
            if i < iMax && j > 0 {
                result.append(Point(i: i + 1, j: j - 1))
            }
            if i < iMax && j < jMax {
                result.append(Point(i: i + 1, j: j + 1))
            }
        }
            
        return result
    }
    
    // MARK: - Row / Column Mutations
    
    /// Returns all values in the specified row index, or `nil` if out of bounds.
    public func row(_ index: Int) -> [T]? {
        guard index >= 0 && index <= iMax else { return nil }
        return values[index]
    }
    
    /// Returns all values in the specified column index, or `nil` if out of bounds.
    public func column(_ index: Int) -> [T]? {
        guard index >= 0 && index <= jMax else { return nil }
        return values.map { $0[index] }
    }
    
    /// Replaces the values in the specified row.
    /// - Parameters:
    ///   - index: The zero-based row index.
    ///   - newRow: The replacement row elements (must match current `columnCount`).
    public mutating func setRow(_ index: Int, to newRow: [T]) {
        guard index >= 0 && index <= iMax, newRow.count == columnCount else { return }
        values[index] = newRow
    }
    
    /// Replaces the values in the specified column.
    /// - Parameters:
    ///   - index: The zero-based column index.
    ///   - newColumn: The replacement column elements (must match current `rowCount`).
    public mutating func setColumn(_ index: Int, to newColumn: [T]) {
        guard index >= 0 && index <= jMax, newColumn.count == rowCount else { return }
        for i in 0...iMax {
            values[i][index] = newColumn[i]
        }
    }
}

// MARK: - Protocol Conformances

extension Grid: Equatable where T: Equatable {}
extension Grid: Sendable where T: Sendable {}
