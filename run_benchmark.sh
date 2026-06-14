#!/bin/bash
mkdir -p dummy_source
for i in {1..10000}; do
  echo "public class Test$i {" > dummy_source/Test$i.java
  echo "    // @GET(\"/api/v1/users\")" >> dummy_source/Test$i.java
  echo "    // String baseUrl = \"https://api.example.com\";" >> dummy_source/Test$i.java
  echo "    // addInterceptor" >> dummy_source/Test$i.java
  echo "    // loadUrl(\"https://example.com\");" >> dummy_source/Test$i.java
  echo "    // private static final String API_KEY = \"secret\";" >> dummy_source/Test$i.java
  echo "}" >> dummy_source/Test$i.java
done
{ time bash plugins/android-reverse-engineering/skills/android-reverse-engineering/scripts/find-api-calls.sh dummy_source > /dev/null; } 2>&1
rm -rf dummy_source
