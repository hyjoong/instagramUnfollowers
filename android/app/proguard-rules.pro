# Android defaults, Flutter embedding rules, and each dependency's consumer
# rules preserve their reflective/native entry points. Keep app-specific rules
# here only when a concrete release regression requires them.

# AppLovin 어댑터를 넣으면 R8가 의존성 속 Apache Tika(파일 형식 판별)의 javax.xml.stream 참조를
# 누락 클래스로 잡아 실패함. Android에 없는 클래스이고 앱에서 그 경로를 쓰지 않아 경고만 끈다.
-dontwarn javax.xml.stream.XMLStreamException
