#!/bin/bash

echo "========================================"
echo " WMS 数据库自动初始化脚本"
echo "========================================"
echo

# 检查MySQL是否安装
echo "[1/4] 检查MySQL安装状态..."
if ! command -v mysql &> /dev/null; then
    echo "❌ MySQL未安装！"
    echo
    echo "请选择安装方式："
    echo "  Ubuntu/Debian: sudo apt install mysql-server"
    echo "  CentOS/RHEL: sudo yum install mysql-server"
    echo "  macOS: brew install mysql"
    echo "  Docker: docker run --name wms-mysql -p 3306:3306 -e MYSQL_ROOT_PASSWORD=root -d mysql:8.0"
    echo
    exit 1
fi
echo "✅ MySQL已安装"
echo

# 检查MySQL服务状态
echo "[2/4] 检查MySQL服务状态..."
if systemctl is-active --quiet mysql || systemctl is-active --quiet mysqld; then
    echo "✅ MySQL服务运行中"
else
    echo "⚠️  MySQL服务未启动，正在尝试启动..."
    sudo systemctl start mysql || sudo systemctl start mysqld
    if [ $? -ne 0 ]; then
        echo "❌ 无法启动MySQL服务"
        exit 1
    fi
    echo "✅ MySQL服务已启动"
fi
echo

# 输入密码
echo "[3/4] 连接MySQL并初始化数据库..."
read -sp "请输入MySQL root密码: " MYSQL_PASSWORD
echo

# 创建数据库
echo
echo "正在创建数据库 wms..."
mysql -u root -p"$MYSQL_PASSWORD" -e "CREATE DATABASE IF NOT EXISTS wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null
if [ $? -ne 0 ]; then
    echo "❌ 数据库创建失败，请检查密码是否正确"
    exit 1
fi
echo "✅ 数据库创建成功"

# 导入表结构
echo
echo "正在导入表结构..."
mysql -u root -p"$MYSQL_PASSWORD" wms < docs/database-schema-no-fk.sql 2>/dev/null
if [ $? -ne 0 ]; then
    echo "❌ 表结构导入失败"
    exit 1
fi
echo "✅ 表结构导入成功"

# 验证表结构
echo
echo "[4/4] 验证数据库表..."
echo
mysql -u root -p"$MYSQL_PASSWORD" wms -e "SHOW TABLES;"
echo

echo "========================================"
echo "✅ 数据库初始化完成！"
echo "========================================"
echo
echo "📝 下一步操作："
echo "  1. 检查 src/main/resources/application.yaml 中的数据库密码配置"
echo "  2. 运行项目：mvn spring-boot:run"
echo "  3. 访问接口：http://localhost:8080/api/product/list"
echo
echo "数据库信息："
echo "  数据库名：wms"
echo "  地址：localhost:3306"
echo "  用户名：root"
echo "  密码：$MYSQL_PASSWORD"
echo
echo "已创建的表："
echo "  - product (商品表)"
echo "  - inventory (库存表)"
echo "  - stock_record (进出货记录表)"
echo
