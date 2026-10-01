package org.example;

public class Session {

    // Klassenvariablen
    private int userid;
    private Integer abteilungsid;
    private Integer klassenid;
    private Integer unterrichtid;
    private Integer schuelerid;
    private String rolle;

    //konstruktor
    /*
    BEISPIEL:
    Session session = new Session(7, 1, 3, 12, null, "Fachlehrer");
     */
    public Session(
            int userid,
            Integer abteilungsid,
            Integer klassenid,
            Integer unterrichtid,
            Integer schuelerid,
            String rolle
    )
    {
        this.userid = userid;
        this.abteilungsid = abteilungsid;
        this.klassenid = klassenid;
        this.unterrichtid = unterrichtid;
        this.schuelerid = schuelerid;
        this.rolle = rolle;
    }

//bsp:  System.out.println(session.getUserid());
    public int getUserid(){
        return userid;
    }

    public String getRolle(){
        return rolle;
    }

    public Integer getAbteilungsid(){
        return abteilungsid;
    }

    public Integer getKlassenid(){
        return klassenid;
    }

    public Integer getUnterrichtid(){
        return unterrichtid;
    }

    public Integer getSchuelerid(){
        return schuelerid;
    }
}