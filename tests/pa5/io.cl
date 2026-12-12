class Main inherits IO {
  main():Object {
    let s:String <- in_string(), n:Int <- in_int() in
      out_string(s.concat("=")).out_int(n+1).out_string("\n")
  };
};
