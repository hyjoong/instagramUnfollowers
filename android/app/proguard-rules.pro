# Android defaults, Flutter embedding rules, and each dependency's consumer
# rules preserve their reflective/native entry points. Keep app-specific rules
# here only when a concrete release regression requires them.

# AdMob 미디에이션(Meta Audience Network): 빌드 시 주석용 클래스만 참조하고 실행에는 쓰지 않음.
# Pangle SDK가 같은 규칙을 넣어 주다가, Pangle을 빼자 R8가 누락 클래스로 실패해서 추가.
-dontwarn com.facebook.infer.annotation.Nullsafe
-dontwarn com.facebook.infer.annotation.Nullsafe$Mode
# 의존성 안의 Apache Tika가 참조하는 javax.xml.stream (Android에 없음, 앱에서 쓰지 않음).
-dontwarn javax.xml.stream.XMLStreamException
