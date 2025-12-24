# MySQL 安装和数据库初始化指南

## 方案一：使用MySQL官方安装包（推荐）

### 1. 下载MySQL

访问MySQL官方下载页面：
```
https://dev.mysql.com/downloads/mysql/
```

或者直接下载（Windows版本）：
```
https://dev.mysql.com/get/Downloads/MySQLInstaller/mysql-installer-community-8.0.40.0.msi
```

### 2. 安装步骤

1. **运行安装程序**
   - 双击下载的 `mysql-installer-community-8.0.40.0.msi`
   - 选择 "Custom" 自定义安装

2. **选择组件**
   - MySQL Server 8.0.40
   - MySQL Workbench（可选，图形化管理工具）

3. **配置MySQL Server**
   - Development Computer（开发模式）
   - Port: 3306（默认）
   - Root密码：设置为 `root`（或您自己的密码）
   - 创建Windows服务：勾选
   - 服务名称：MySQL80

4. **完成安装**

### 3. 验证安装

打开命令提示符（CMD）：
```bash
# 检查MySQL版本
mysql --version

# 登录MySQL
mysql -u root -p
# 输入密码：root
```

---

## 方案二：使用Chocolatey安装（快速）

### 1. 安装Chocolatey（如果没有）

以管理员身份打开PowerShell：
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### 2. 安装MySQL

```powershell
choco install mysql -y
```

### 3. 启动MySQL服务

```powershell
net start mysql
```

---

## 方案三：使用Docker（最简单，适合开发）

### 1. 安装Docker Desktop

下载并安装：
```
https://www.docker.com/products/docker-desktop/
```

### 2. 运行MySQL容器

```bash
docker run --name wms-mysql -p 3306:3306 -e MYSQL_ROOT_PASSWORD=root -d mysql:8.0
```

### 3. 验证运行

```bash
docker ps
```

---

## 数据库初始化步骤

### 方法1：使用命令行

#### 1. 登录MySQL
```bash
mysql -u root -p
# 输入密码：root
```

#### 2. 创建数据库
```sql
CREATE DATABASE wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE wms;
```

#### 3. 导入建表SQL
```sql
SOURCE d:/wenhao/wms/docs/database-schema-no-fk.sql;
```

或者在命令行直接执行：
```bash
mysql -u root -p wms < d:/wenhao/wms/docs/database-schema-no-fk.sql
```

#### 4. 验证表是否创建成功
```sql
USE wms;
SHOW TABLES;
DESCRIBE product;
DESCRIBE inventory;
DESCRIBE stock_record;
```

### 方法2：使用MySQL Workbench（图形化）

1. 打开MySQL Workbench
2. 连接到MySQL Server（localhost:3306）
3. 点击 "Create Schema" 创建数据库 `wms`
4. 选择 `wms` 数据库
5. 点击 "File" -> "Run SQL Script"
6. 选择 `d:\wenhao\wms\docs\database-schema-no-fk.sql`
7. 点击 "Run"

---

## 更新项目配置

### 1. 修改 application.yaml

编辑 `d:\wenhao\wms\src\main\resources\application.yaml`：

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/wms?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai
    username: root
    password: root  # 修改为您设置的密码
    driver-class-name: com.mysql.cj.jdbc.Driver
```

---

## 测试数据库连接

### 方法1：使用Java程序测试

创建测试文件 `d:\wenhao\wms\TestConnection.java`：

```java
import java.sql.Connection;
import java.sql.DriverManager;

public class TestConnection {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/wms?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai";
        String user = "root";
        String password = "root";

        try {
            Connection conn = DriverManager.getConnection(url, user, password);
            System.out.println("✅ 数据库连接成功！");
            conn.close();
        } catch (Exception e) {
            System.out.println("❌ 数据库连接失败：" + e.getMessage());
        }
    }
}
```

运行：
```bash
cd d:\wenhao\wms
javac TestConnection.java
java TestConnection
```

### 方法2：使用Spring Boot测试

启动项目：
```bash
cd d:\wenhao\wms
mvn spring-boot:run
```

查看日志，如果出现以下信息表示连接成功：
```
HikariPool-1 - Starting...
HikariPool-1 - Start completed.
```

---

## 常见问题解决

### 问题1：无法连接到MySQL
**解决方案：**
```bash
# 检查MySQL服务是否启动
net start mysql

# 或使用服务管理器启动
services.msc
# 找到MySQL80服务，右键启动
```

### 问题2：密码错误
**解决方案：**
```sql
# 重置root密码
ALTER USER 'root'@'localhost' IDENTIFIED BY 'root';
FLUSH PRIVILEGES;
```

### 问题3：端口3306被占用
**解决方案：**
```bash
# 查看端口占用
netstat -ano | findstr :3306

# 修改MySQL端口或关闭占用程序
```

### 问题4：时区问题
**解决方案：**
在 `application.yaml` 的连接URL中添加：
```
serverTimezone=Asia/Shanghai
```

---

## 快速启动脚本

### Windows批处理脚本（init-database.bat）

创建 `d:\wenhao\wms\init-database.bat`：

```batch
@echo off
echo ========================================
echo MySQL数据库初始化脚本
echo ========================================

echo.
echo [1] 检查MySQL服务状态...
net start | findstr MySQL
if %errorlevel% neq 0 (
    echo MySQL服务未启动，正在启动...
    net start mysql80
)

echo.
echo [2] 创建数据库并导入表结构...
mysql -u root -proot -e "CREATE DATABASE IF NOT EXISTS wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -proot wms < docs\database-schema-no-fk.sql

echo.
echo [3] 验证表结构...
mysql -u root -proot wms -e "SHOW TABLES;"

echo.
echo ========================================
echo ✅ 数据库初始化完成！
echo ========================================
pause
```

运行：
```bash
cd d:\wenhao\wms
init-database.bat
```

---

## 推荐的安装方式总结

| 方式 | 优点 | 缺点 | 推荐度 |
|------|------|------|--------|
| **官方安装包** | 稳定、功能完整 | 安装步骤较多 | ⭐⭐⭐⭐⭐ |
| **Chocolatey** | 快速、自动化 | 需要先安装Chocolatey | ⭐⭐⭐⭐ |
| **Docker** | 隔离、便于管理 | 需要Docker环境 | ⭐⭐⭐⭐ |

---

## 下一步

安装完成后：

1. ✅ 启动MySQL服务
2. ✅ 创建wms数据库
3. ✅ 导入表结构
4. ✅ 修改application.yaml密码
5. ✅ 启动Spring Boot项目
6. ✅ 测试API接口

---

**文档创建时间：** 2025-12-22
**适用系统：** Windows 10/11
**MySQL版本：** 8.0+
