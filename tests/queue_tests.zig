const std = @import("std");
const testing = std.testing;
const root = @import("zslay");

test "Queue: zero-allocation ring buffer" {
    // DOD rule: Zero-Allocation runtime, pre-allocated static contexts
    var backing_buffer: [4]u32 = undefined;
    var q = root.Queue(u32).init(&backing_buffer);

    try testing.expectEqual(0, q.len);

    try q.push_back(10);
    try q.push_back(20);
    try q.push_back(30);
    try q.push_back(40);

    try testing.expectError(error.QueueFull, q.push_back(50));

    try testing.expectEqual(@as(u32, 10), q.pop_front().?);
    try testing.expectEqual(@as(u32, 20), q.pop_front().?);

    try q.push_back(50);
    try q.push_back(60);

    try testing.expectError(error.QueueFull, q.push_back(70));

    try testing.expectEqual(@as(u32, 30), q.pop_front().?);
    try testing.expectEqual(@as(u32, 40), q.pop_front().?);
    try testing.expectEqual(@as(u32, 50), q.pop_front().?);
    try testing.expectEqual(@as(u32, 60), q.pop_front().?);
    try testing.expectEqual(null, q.pop_front());
}

test "Queue: push_front and pop_back" {
    var backing_buffer: [2]u32 = undefined;
    var q = root.Queue(u32).init(&backing_buffer);

    try q.push_front(1);
    try q.push_back(2);
    try testing.expectError(error.QueueFull, q.push_front(3));

    try testing.expectEqual(@as(u32, 2), q.pop_back().?);
    try testing.expectEqual(@as(u32, 1), q.pop_front().?);
    try testing.expectEqual(null, q.pop_back());
}

test "Queue: empty buffer rejects pushes" {
    var empty: [0]u32 = .{};
    var q = root.Queue(u32).init(&empty);

    try testing.expectError(error.QueueFull, q.push_back(1));
    try testing.expectError(error.QueueFull, q.push_front(1));
    try testing.expectEqual(null, q.pop_front());
    try testing.expectEqual(null, q.pop_back());
}

test "Queue: capacity one wraps and clear resets indices" {
    var backing_buffer: [1]u32 = undefined;
    var q = root.Queue(u32).init(&backing_buffer);

    try q.push_back(7);
    try testing.expectError(error.QueueFull, q.push_front(8));
    try testing.expectEqual(@as(u32, 7), q.pop_front().?);
    try testing.expectEqual(null, q.front());

    try q.push_front(9);
    try testing.expectEqual(@as(u32, 9), q.pop_back().?);

    try q.push_back(11);
    try testing.expectError(error.QueueFull, q.push_back(12));
    q.clear();
    try testing.expectEqual(@as(usize, 0), q.len);
    try testing.expectEqual(null, q.front());

    try q.push_back(13);
    try testing.expectEqual(@as(u32, 13), q.pop_front().?);
}

test "Queue: discard_front preserves bounded indices across wrap" {
    var backing_buffer: [3]u32 = undefined;
    var q = root.Queue(u32).init(&backing_buffer);

    try q.push_back(1);
    try q.push_back(2);
    try q.push_back(3);
    try testing.expectEqual(@as(usize, 0), q.head);
    try testing.expectEqual(@as(usize, 0), q.tail);

    q.discard_front();
    q.discard_front();
    try testing.expectEqual(@as(usize, 2), q.head);
    try testing.expectEqual(@as(usize, 1), q.len);

    try q.push_back(4);
    try q.push_back(5);
    try testing.expectEqual(@as(usize, 2), q.head);
    try testing.expectEqual(@as(usize, 2), q.tail);
    try testing.expectEqual(@as(usize, 3), q.len);

    try testing.expectEqual(@as(u32, 3), q.pop_front().?);
    try testing.expectEqual(@as(u32, 4), q.pop_front().?);
    try testing.expectEqual(@as(u32, 5), q.pop_front().?);
    try testing.expectEqual(null, q.front());
    try testing.expectEqual(@as(usize, 0), q.len);
}
