class Main inherits IO {
  x:Int <- 9;
  main():Object {{
    let x:Int <- x+1, y:Int <- x*(let x:Int <- x+1 in x) in
      out_int(y).out_int(x);
    out_int(x).out_string("\n");
  }};
};
