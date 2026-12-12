class Main inherits IO {
  n:Int;
  next():Int { n <- n+1 };
  receiver():SELF_TYPE {{ next(); self; }};
  digits(a:Int,b:Int,c:Int):Int {{ a <- a*100; a+b*10+c; }};
  main():Object {{
    out_int(receiver().digits(next(),next(),next()));
    out_int(n).out_string("\n");
  }};
};
