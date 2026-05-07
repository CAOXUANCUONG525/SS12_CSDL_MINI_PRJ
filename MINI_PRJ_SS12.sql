
CREATE DATABASE SS12;
USE SS12;

-- 2. TẠO CÁC BẢNG (TABLES)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX (created_at)
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20) DEFAULT 'pending',
    PRIMARY KEY (user_id, friend_id),
    CHECK (user_id != friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

-- 3

-- Xem user
CREATE VIEW vw_UserInfo AS 
SELECT user_id, username, email, created_at FROM users;

--  tương tác bài viết
CREATE VIEW vw_PostStatistics AS
SELECT p.post_id, p.content, u.username,
       (SELECT COUNT(*) FROM likes WHERE post_id = p.post_id) AS total_likes,
       (SELECT COUNT(*) FROM comments WHERE post_id = p.post_id) AS total_cmts
FROM posts p 
JOIN users u ON p.user_id = u.user_id;

DELIMITER 

-- [REQ-03] Đăng ký
CREATE PROCEDURE sp_RegisterUser(p_user VARCHAR(50), p_pass VARCHAR(255), p_mail VARCHAR(100))
BEGIN
    INSERT INTO users (username, password, email) VALUES (p_user, p_pass, p_mail);
END 

-- [REQ-04] Đăng bài
CREATE PROCEDURE sp_CreatePost(p_user_id INT, p_content TEXT)
BEGIN
    INSERT INTO posts (user_id, content) VALUES (p_user_id, p_content);
    SELECT LAST_INSERT_ID() AS new_post_id;
END 

-- [REQ-05] Lấy danh sách bạn bè phân trang
CREATE PROCEDURE sp_GetFriends(p_user_id INT, p_limit INT, p_offset INT)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END 

-- [QUERY] Lấy Newsfeed (Bài viết mới nhất)
CREATE PROCEDURE sp_GetNewsfeed(p_limit INT)
BEGIN
    SELECT p.post_id, p.content, p.created_at, u.username
    FROM posts p
    JOIN users u ON p.user_id = u.user_id
    ORDER BY p.created_at DESC
    LIMIT p_limit;
END 

-- [QUERY] Lấy bình luận của một bài viết
CREATE PROCEDURE sp_GetComments(p_post_id INT)
BEGIN
    SELECT c.content, c.created_at, u.username
    FROM comments c
    JOIN users u ON c.user_id = u.user_id
    WHERE c.post_id = p_post_id
    ORDER BY c.created_at ASC;
END 

DELIMITER ;

-- 5. DỮ LIỆU MẪU & KIỂM TRA

INSERT INTO users (username, password, email) VALUES 
('tuan_anh', '123', 'tuan@gmail.com'), ('minh_hang', '123', 'hang@gmail.com'), ('quang_hai', '123', 'hai@gmail.com');

INSERT INTO posts (user_id, content) VALUES (1, 'Chào sân!'), (2, 'Phở ngon lắm.');


INSERT INTO likes (user_id, post_id) VALUES (2, 1), (3, 1);
INSERT INTO comments (user_id, post_id, content) VALUES (2, 1, 'Chào bạn!');
INSERT INTO friends (user_id, friend_id, status) VALUES (1, 2, 'accepted');

SELECT * FROM vw_PostStatistics; 
CALL sp_GetNewsfeed(10);        
CALL sp_GetComments(1);         
