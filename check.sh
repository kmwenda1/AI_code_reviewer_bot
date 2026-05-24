#!/bin/bash
# Pre-Deployment Checklist Script
# Run this to verify everything is ready before deployment

set -e

echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║     AI CODE REVIEW BOT - PRE-DEPLOYMENT CHECKLIST             ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

CHECKS_PASSED=0
CHECKS_FAILED=0

check_file() {
    if [ -f "$1" ]; then
        echo "✓ $1 exists"
        ((CHECKS_PASSED++))
    else
        echo "✗ $1 is missing"
        ((CHECKS_FAILED++))
    fi
}

check_directory() {
    if [ -d "$1" ]; then
        echo "✓ $1/ directory exists"
        ((CHECKS_PASSED++))
    else
        echo "✗ $1/ directory is missing"
        ((CHECKS_FAILED++))
    fi
}

check_executable() {
    if [ -x "$1" ]; then
        echo "✓ $1 is executable"
        ((CHECKS_PASSED++))
    else
        echo "✗ $1 is not executable"
        ((CHECKS_FAILED++))
    fi
}

echo "1️⃣  Checking Configuration Files"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
check_file "pom.xml"
check_file "docker compose.yml"
check_file "Dockerfile"
check_file "application.properties"
check_file ".env.example"
echo ""

echo "2️⃣  Checking Documentation"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
check_file "README.md"
check_file "SETUP_GUIDE.md"
check_file "COMPLETED.md"
echo ""

echo "3️⃣  Checking Scripts"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
check_executable "start.sh"
echo ""

echo "4️⃣  Checking Source Code"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
check_directory "src"
check_directory "src/main"
check_directory "src/main/java"
check_directory "src/main/resources"
echo ""

echo "5️⃣  Checking for Environment Configuration"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ -f ".env" ]; then
    echo "✓ .env file exists (configured)"
    ((CHECKS_PASSED++))
    # Check for required variables
    if grep -q "SPRING_AI_OPENAI_API_KEY=" .env; then
        echo "  ✓ SPRING_AI_OPENAI_API_KEY is set"
        ((CHECKS_PASSED++))
    else
        echo "  ✗ SPRING_AI_OPENAI_API_KEY is not set"
        ((CHECKS_FAILED++))
    fi
else
    echo "⚠ .env file not found (create with: cp .env.example .env)"
    ((CHECKS_FAILED++))
fi
echo ""

echo "6️⃣  Checking System Requirements"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -1 | grep -oP '(?<=")[^"]*' || echo "unknown")
    echo "✓ Java is installed: $JAVA_VERSION"
    ((CHECKS_PASSED++))
else
    echo "✗ Java is not installed"
    ((CHECKS_FAILED++))
fi

if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version 2>/dev/null)
    echo "✓ Docker is installed: $DOCKER_VERSION"
    ((CHECKS_PASSED++))
else
    echo "⚠ Docker is not installed (needed for containerized deployment)"
fi

if command -v docker compose &> /dev/null || docker compose version &> /dev/null 2>&1; then
    echo "✓ Docker Compose is available"
    ((CHECKS_PASSED++))
else
    echo "⚠ Docker Compose not found (needed for docker compose up)"
fi

if command -v mvn &> /dev/null; then
    MVN_VERSION=$(mvn -v 2>&1 | head -1)
    echo "✓ Maven is installed: $MVN_VERSION"
    ((CHECKS_PASSED++))
else
    echo "⚠ Maven is not installed (needed for local build)"
fi
echo ""

echo "7️⃣  XML Validation"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if python3 -c "import xml.etree.ElementTree as ET; ET.parse('pom.xml')" 2>/dev/null; then
    echo "✓ pom.xml is valid XML"
    ((CHECKS_PASSED++))
else
    echo "✗ pom.xml has XML syntax errors"
    ((CHECKS_FAILED++))
fi

if python3 -c "import xml.etree.ElementTree as ET; ET.parse('docker compose.yml')" 2>/dev/null; then
    echo "✓ docker compose.yml is valid XML"
    ((CHECKS_PASSED++))
else
    echo "✗ docker compose.yml has XML syntax errors"
    ((CHECKS_FAILED++))
fi
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "SUMMARY: $CHECKS_PASSED passed, $CHECKS_FAILED failed"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ $CHECKS_FAILED -eq 0 ]; then
    echo "🎉 All checks passed! Ready for deployment."
    echo ""
    echo "Quick start options:"
    echo "  1. Docker (recommended): ./start.sh docker"
    echo "  2. Local development:    ./start.sh local"
    echo "  3. Manual:               docker compose up --build"
    exit 0
else
    echo "❌ Some checks failed. Please fix the issues above."
    exit 1
fi

